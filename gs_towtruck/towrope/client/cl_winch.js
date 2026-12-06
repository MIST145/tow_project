// Winch mode: control the winch from outside the vehicle through a target option.
// Requires a rope that is already attached (state bag 'RopeAttachedVehicle'), see cl_main.js. `ropeList` is defined in cl_main.js.

let winchVehicle = null;
let winchFinish = null;

const WinchJobAllowed = () => {
	if (!Config.RequiredJobs || Config.RequiredJobs.length === 0) return true;
	return Config.RequiredJobs.includes(GetPlayerJob());
};

// Returns the entity attached with the rope to the given tow vehicle (or null)
const GetRopeTarget = (vehicle) => {
	if (!DoesEntityExist(vehicle)) return null;
	const info = Entity(vehicle).state.RopeAttachedVehicle;
	if (info == null) return null;
	const netId = info[0];
	if (!NetworkDoesNetworkIdExist(netId)) return null;
	const entity = NetworkGetEntityFromNetworkId(netId);
	if (!DoesEntityExist(entity)) return null;
	return { entity, netId, yOffsetSign: info[1] };
};

const CanStartWinch = (vehicle) => {
	if (!Config.Winch || !Config.Winch.Enabled || winchVehicle != null) return false;
	if (Config.TowVehicles[GetEntityModel(vehicle)] == null) return false;
	if (ropeList[vehicle] == null) return false;
	const ped = PlayerPedId();
	if (IsPedInAnyVehicle(ped, true) || Functions.IsPlayerDead()) return false;
	if (!WinchJobAllowed()) return false;
	return GetRopeTarget(vehicle) != null;
};

const RequestEntityControl = async (entity, timeout) => {
	if (!DoesEntityExist(entity)) return false;
	const startTime = GetGameTimer();
	NetworkRequestControlOfEntity(entity);
	while (!NetworkHasControlOfEntity(entity) && GetGameTimer() - startTime < timeout) {
		await Delay(10);
		NetworkRequestControlOfEntity(entity);
	}
	return NetworkHasControlOfEntity(entity);
};

const WaitForRopeRemoval = async (vehicle, timeout) => {
	const startTime = GetGameTimer();
	while (Entity(vehicle).state.RopeAttachedVehicle != null && GetGameTimer() - startTime < timeout) {
		await Delay(50);
	}
	return Entity(vehicle).state.RopeAttachedVehicle == null;
};

// Starts or stops pulling ('in') / releasing ('out') the rope. The entity owner of the towed vehicle executes the winding,
// the other players relay through the server (same flow as the driver winch in cl_main.js).
const WinchApplyMode = (vehicle, target, mode, start) => {
	const rope = ropeList[vehicle];
	const vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle);
	const isOwner = PlayerId() == NetworkGetEntityOwner(target.entity);

	if (start) {
		if (!isOwner) {
			emitNet(mode == 'in' ? 'gs_towrope:StartWindRope' : 'gs_towrope:StartUnwindRope', vehicleNetId, target.netId);
			return;
		}
		if (rope == null) return;
		if (mode == 'in') StartRopeWinding(rope);
		else StartRopeUnwindingFront(rope);
	} else {
		if (isOwner) {
			if (rope != null) {
				StopRopeWinding(rope);
				StopRopeUnwindingFront(rope);
			}
			emitNet('gs_towrope:RopeResetLength', vehicleNetId, target.netId, target.yOffsetSign);
		} else {
			emitNet('gs_towrope:StopWindRope', vehicleNetId, target.netId, target.yOffsetSign);
		}
	}
};

const StartWinchMode = async (vehicle) => {
	if (!CanStartWinch(vehicle)) return;
	winchVehicle = vehicle;

	// Take control of the towed vehicle (so winding and steering run locally) and of the tow vehicle (to keep it in place).
	const firstTarget = GetRopeTarget(vehicle);
	if (firstTarget) await RequestEntityControl(firstTarget.entity, 1500);
	await RequestEntityControl(vehicle, 1000);

	if (GetRopeTarget(vehicle) == null) {
		winchVehicle = null;
		return;
	}

	Functions.ShowNotification({ message: Config.Locales['winchStarted'] });

	const keys = Config.Winch.Keys;
	let currentMode = null;
	let nextStartAt = 0;
	let frozen = false;
	let steer = firstTarget ? GetVehicleSteeringAngle(firstTarget.entity) : 0.0;
	let lastDisplayedMode = undefined;

	const showWinchUI = (mode) => {
		if (mode === lastDisplayedMode) return;
		lastDisplayedMode = mode;
		const statusLabel = mode == 'in' ? Config.Locales['winchPulling'] : mode == 'out' ? Config.Locales['winchReleasing'] : Config.Locales['winchIdle'];
		exports.ox_lib.showTextUI(
			'[⬆️] Hold to pull  \n' +
			'[⬇️] Hold to release  \n' +
			'[⬅️➡️] Steer towed vehicle  \n' +
			'[E] Attach to bed  \n' +
			'[❌] Stop winch  \n' +
			'Status: ' + statusLabel,
			{ position: 'right-center', style: { borderRadius: 1, backgroundColor: '#0d0d0d', color: 'orange' } }
		);
	};

	const finish = async (options = {}) => {
		if (winchVehicle != vehicle) return;
		clearTick(tick);

		const target = DoesEntityExist(vehicle) ? GetRopeTarget(vehicle) : null;
		if (DoesEntityExist(vehicle)) {
			if (currentMode != null && target) WinchApplyMode(vehicle, target, currentMode, false);
			if (frozen) FreezeEntityPosition(vehicle, false);
		}

		currentMode = null;
		frozen = false;
		winchVehicle = null;
		winchFinish = null;
		exports.ox_lib.hideTextUI();
		Functions.ShowNotification({ message: Config.Locales['winchStopped'] });

		if (options.removeRope && DoesEntityExist(vehicle)) {
			emitNet('gs_towrope:DetachRope', NetworkGetNetworkIdFromEntity(vehicle));
			if (options.attach && target) {
				await WaitForRopeRemoval(vehicle, 3000);
				emit('gs_towtruck:AttachRopedVehicle', NetworkGetNetworkIdFromEntity(vehicle), NetworkGetNetworkIdFromEntity(target.entity));
			}
		}
	};
	winchFinish = finish;

	const tick = setTick(() => {
		const ped = PlayerPedId();
		const target = GetRopeTarget(vehicle);
		const rope = ropeList[vehicle];

		if (IsControlJustPressed(0, keys.attach)) {
			finish({ removeRope: true, attach: true });
			return;
		}

		if (IsControlJustPressed(0, keys.exit)) {
			finish({ removeRope: true });
			return;
		}

		// Leave the winch mode when something is not right anymore
		if (
			!DoesEntityExist(vehicle) ||
			target == null ||
			rope == null ||
			IsPedInAnyVehicle(ped, true) ||
			Functions.IsPlayerDead() ||
			Functions.CalcDist(GetEntityCoords(ped, true), GetEntityCoords(vehicle, true)) > Config.Winch.MaxUseDistance
		) {
			finish();
			return;
		}

		// Block the default actions of the arrow keys (phone, etc.)
		DisableControlAction(0, keys.pull, true);
		DisableControlAction(0, keys.release, true);
		DisableControlAction(0, keys.left, true);
		DisableControlAction(0, keys.right, true);
		DisableControlAction(0, 27, true);

		// Help text with the status
		showWinchUI(currentMode);

		// Pull / release
		const pull = IsDisabledControlPressed(0, keys.pull);
		const release = IsDisabledControlPressed(0, keys.release);
		let desired = null;
		if (pull && !release) desired = 'in';
		else if (release && !pull) desired = 'out';

		const ropeDist = RopeGetDistanceBetweenEnds(rope);
		if (desired == 'in' && ropeDist <= Config.MinimumRopeLength) desired = null;
		if (desired == 'out' && ropeDist >= Config.MaxRopeLength) desired = null;

		if (desired != currentMode) {
			if (currentMode != null) {
				// Always stop first, a new mode can only start after a short pause
				WinchApplyMode(vehicle, target, currentMode, false);
				currentMode = null;
				if (frozen) {
					FreezeEntityPosition(vehicle, false);
					frozen = false;
				}
				nextStartAt = GetGameTimer() + Config.Winch.SwitchDelay;
			} else if (GetGameTimer() >= nextStartAt) {
				WinchApplyMode(vehicle, target, desired, true);
				currentMode = desired;
				if (NetworkHasControlOfEntity(vehicle)) {
					FreezeEntityPosition(vehicle, true);
					frozen = true;
				}
			}
		}

		// Steering of the towed vehicle (only when nobody is driving it and we have control)
		const left = IsDisabledControlPressed(0, keys.left);
		const right = IsDisabledControlPressed(0, keys.right);
		let steerDir = 0;
		if (left && !right) steerDir = 1;
		else if (right && !left) steerDir = -1;
		if (Config.Winch.InvertSteer) steerDir = -steerDir;

		if (GetPedInVehicleSeat(target.entity, -1) == 0) {
			if (!NetworkHasControlOfEntity(target.entity)) NetworkRequestControlOfEntity(target.entity);
			if (NetworkHasControlOfEntity(target.entity)) {
				if (steerDir != 0) {
					const max = Config.Winch.MaxSteerAngle;
					steer = Math.max(-max, Math.min(max, steer + steerDir * Config.Winch.SteerSpeed * GetFrameTime()));
				}
				SetVehicleSteeringAngle(target.entity, steer);
				if (currentMode != null || steerDir != 0) SetVehicleHandbrake(target.entity, false);
			}
		}
	});
};

// Events sent by the server to the entity owner of the towed vehicle
onNet('gs_towrope:StartUnwindRopeClient', (vehicleNetId) => {
	if (!NetworkDoesNetworkIdExist(vehicleNetId)) return;
	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle) || ropeList[vehicle] == null) return;
	if (RopeGetDistanceBetweenEnds(ropeList[vehicle]) >= Config.MaxRopeLength) return;
	StartRopeUnwindingFront(ropeList[vehicle]);
});

onNet('gs_towrope:StopWindRopeClient', (vehicleNetId) => {
	// The winding itself is stopped in cl_main.js, this also stops the unwinding
	if (!NetworkDoesNetworkIdExist(vehicleNetId)) return;
	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle) || ropeList[vehicle] == null) return;
	StopRopeUnwindingFront(ropeList[vehicle]);
});

// Target options (ox_target or qb-target)
let winchTargetState = 0; // 0 = not registered, 1 = registering/registered

const RegisterWinchTargets = async () => {
	if (!Config.Winch || !Config.Winch.Enabled || winchTargetState != 0) return;
	winchTargetState = 1;

	let system = null;
	for (let i = 0; i < 60 && system == null; i++) {
		if (GetResourceState('ox_target') == 'started') system = 'ox_target';
		else if (GetResourceState('qb-target') == 'started') system = 'qb-target';
		else await Delay(500);
	}

	if (system == null) {
		winchTargetState = 0;
		console.log('[gs_towtruck] No target resource (ox_target / qb-target) found, the winch mode target option is not available.');
		return;
	}

	const distance = Config.Winch.TargetDistance || 3.0;
	const options = [
		{
			name: 'gs_towrope_winch_use',
			icon: 'fa-solid fa-gears',
			label: Config.Locales['winchUse'],
			distance,
			canInteract: (entity) => CanStartWinch(entity),
			onSelect: (data) => StartWinchMode(data.entity),
		},
		{
			name: 'gs_towrope_winch_stop',
			icon: 'fa-solid fa-hand',
			label: Config.Locales['winchStop'],
			distance,
			canInteract: (entity) => winchVehicle != null && winchVehicle == entity,
			onSelect: () => {
				if (winchFinish) winchFinish({ removeRope: true });
			},
		},
	];

	if (system == 'ox_target') {
		exports.ox_target.addGlobalVehicle(options);
	} else {
		const qbOptions = options.map((opt, i) => ({
			num: i + 1,
			icon: opt.icon,
			label: opt.label,
			canInteract: (entity) => opt.canInteract(entity),
			action: (entity) => opt.onSelect({ entity }),
		}));
		exports['qb-target'].AddGlobalVehicle({ options: qbOptions, distance });
	}
};

RegisterWinchTargets();

on('onClientResourceStart', (resourceName) => {
	if (resourceName == 'ox_target' || resourceName == 'qb-target') RegisterWinchTargets();
});

on('onClientResourceStop', (resourceName) => {
	if (resourceName == 'ox_target' || resourceName == 'qb-target') winchTargetState = 0;
	if (resourceName == GetCurrentResourceName() && winchFinish) winchFinish();
});
