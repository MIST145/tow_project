let ESX = null;
let QBCore = null;

if (GetResourceState('es_extended') == 'started') {
    ESX = exports['es_extended'].getSharedObject();
} else if (GetResourceState('qb-core') == 'started') {
    QBCore = exports['qb-core'].GetCoreObject();
}

const CanUseTowrope = (_playerId) => true;


onNet('gs_towrope:AttachRope', (vehicleNetId, attachedVehicleNetId, yOffsetSign) => {
	const src = source;

	if (!CanUseTowrope(src)) return;

	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle)) return;

	const attachedVehicle = NetworkGetEntityFromNetworkId(attachedVehicleNetId);
	if (!DoesEntityExist(attachedVehicle)) return;

	Entity(vehicle).state.RopeAttachedVehicle = [attachedVehicleNetId, yOffsetSign];
});

onNet('gs_towrope:DetachRope', (vehicleNetId) => {
	const src = source;

	if (!CanUseTowrope(src)) return;

	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle)) return;

	Entity(vehicle).state.RopeAttachedVehicle = null;
});

onNet('gs_towrope:StartWindRope', (vehicleNetId, attachedVehicleNetId) => {
	const src = source;

	// Check if the vehicle exists
	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle)) return;

	// Check if the attached vehicle exists
	const attachedVehicle = NetworkGetEntityFromNetworkId(attachedVehicleNetId);
	if (!DoesEntityExist(attachedVehicle)) return;

	// Start the winding on the entity owner
	const entityOwner = NetworkGetEntityOwner(attachedVehicle);
	emitNet('gs_towrope:StartWindRopeClient', entityOwner, vehicleNetId);
});

onNet('gs_towrope:StopWindRope', (vehicleNetId, attachedVehicleNetId, yOffsetSign) => {
	const src = source;

	// Check if the vehicle exists
	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle)) return;

	// Check if the attached vehicle exists
	const attachedVehicle = NetworkGetEntityFromNetworkId(attachedVehicleNetId);
	if (!DoesEntityExist(attachedVehicle)) return;

	// Stop the winding on the entity owner
	const entityOwner = NetworkGetEntityOwner(attachedVehicle);
	emitNet('gs_towrope:StopWindRopeClient', entityOwner, vehicleNetId);

	// Ensure all the clients have the same rope length
	emitNet('gs_towrope:RopeResetLenghtClient', -1, vehicleNetId, attachedVehicleNetId, yOffsetSign);
});

onNet('gs_towrope:RopeResetLength', (vehicleNetId, attachedVehicleNetId, yOffsetSign) => {
	const src = source;

	// Check if the vehicle exists
	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle)) return;

	// Check if the attached vehicle exists
	const attachedVehicle = NetworkGetEntityFromNetworkId(attachedVehicleNetId);
	if (!DoesEntityExist(attachedVehicle)) return;

	// Ensure all the clients have the same rope length
	emitNet('gs_towrope:RopeResetLenghtClient', -1, vehicleNetId, attachedVehicleNetId, yOffsetSign);
});

// Distance check between the player and an entity (server side, used by the winch mode events).
const IsPlayerNearEntity = (src, entity, maxDist) => {
	const ped = GetPlayerPed(src);
	if (!ped || ped == 0) return false;
	const [px, py, pz] = GetEntityCoords(ped);
	const [ex, ey, ez] = GetEntityCoords(entity);
	return Math.hypot(px - ex, py - ey, pz - ez) <= maxDist;
};

onNet('gs_towrope:StartUnwindRope', (vehicleNetId, attachedVehicleNetId) => {
	const src = source;

	// Only allowed jobs, standing close to the tow vehicle
	if (!CanUseTowrope(src)) return;

	// Check if the vehicle exists
	const vehicle = NetworkGetEntityFromNetworkId(vehicleNetId);
	if (!DoesEntityExist(vehicle)) return;
	if (!IsPlayerNearEntity(src, vehicle, 25.0)) return;

	// Check if the attached vehicle exists
	const attachedVehicle = NetworkGetEntityFromNetworkId(attachedVehicleNetId);
	if (!DoesEntityExist(attachedVehicle)) return;

	// Start the unwinding on the entity owner
	const entityOwner = NetworkGetEntityOwner(attachedVehicle);
	emitNet('gs_towrope:StartUnwindRopeClient', entityOwner, vehicleNetId);
});
