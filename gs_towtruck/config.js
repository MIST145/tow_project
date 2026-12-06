Config = {};

// Only these jobs can interact with the tow rope. Supports ESX and QBCore by default. If using a different framework, edit cl_playerjob.js.
Config.RequiredJobs = [];

// The keys through which the player controls the rope.
Config.Keys = {
	interact: 38,      // E key, also change keyIndicator below in Config.Locales
	cancel: 73,        // X key
	wind: 172,         // Arrow Up key
};

// All vehicles below have a tow rope that can be used. The x-y-z coordinates are the location with respect to the center of the vehicle, where to rope can be picked up.
// Two formats are supported per model:
//   [x, y, z]                                  -> fixed attach point.
//   { default: [x, y, z], lowered: [x, y, z],  -> 'lowered' is used while the vehicle state bag below is true (e.g. flatbed ramp lowered).
//     stateKey: 'bedLowered' }                    'stateKey' is optional (defaults to 'bedLowered'), set it if your ramp script uses another state bag name.
// If you are using our flatbed script (https://gamzkystore.com/free-package/flatbed-script), it sets 'bedLowered' automatically.
// Any other model with a movable ramp only needs a 'lowered' point and a ramp script that sets the same state bag on the vehicle.
Config.TowVehicles = {
	[GetHashKey('flatbed')]: { default: [0.0, 0.9, 0.6], lowered: [0.0, -3.5, 0.8] },
	// [GetHashKey('flatbed3')]: { default: [0.0, 0.9, 0.6], lowered: [0.0, -3.5, 0.8] },
	[GetHashKey('flatbed3')]: { default: [0.0, 0.5728, 0.8667], lowered: [0.0, -3.8344, 0.6113] },
	// [GetHashKey('flatbed4')]: { default: [0.0, -1.25, 0.6], lowered: [0.0, -5.45, 0.85] },
	[GetHashKey('flatbed4')]: { default: [-0.0064, -1.2481, 0.9084], lowered: [0.0065, -5.3881, 0.4926] },
	// [GetHashKey('scaniatow')]: { default: [0.0, 0.63, 0.7], lowered: [0.0, -5.24, 0.65] },
	[GetHashKey('scaniatow')]: { default: [0.0, 0.9368, 0.751], lowered: [-0.0025, -5.1492, 0.3596] },
	// [GetHashKey('scaniatow')]: { default: [0.0476, 0.8182, 0.7582], lowered: [-0.1326, -5.4709, 0.3588] },
	// [GetHashKey('337flatbed')]: { default: [0.0, 1.10, 0.6], lowered: [0.0, -5.12, 0.22] },
	[GetHashKey('337flatbed')]: { default: [0.0, 1.232, 0.5679], lowered: [0.0, -4.9731, 0.250] },
	[GetHashKey('kamacho')]: [0.0, 2.6, 0.3],
	[GetHashKey('ibcarhauler')]: [0.0, -1.37, 0.83],
	[GetHashKey('mesa3')]: [0.0, 2.2, 0.0],
	[GetHashKey('slamtruck')]: [0.0, 0.84, 0.52],
	[GetHashKey('f550rbc')]: { default: [-0.0116, -1.5166, 0.4055], lowered: [-0.0049, -4.7819, 0.8996] },
	[GetHashKey('bc205500w')]: { default: [-0.0252, -0.6972, 0.4102], lowered: [-0.0184, -5.6395, 0.6375] },
	[GetHashKey('dl550mec')]: { default: [-0.0097, -1.5074, 0.4487], lowered: [0.0109, -4.5784, 1.0656] },
	[GetHashKey('16ramrb')]: { default: [-0.0359, -0.3369, 0.196], lowered: [-0.1594, -3.535, 0.9248] },
	[GetHashKey('ramflatbed')]: { default: [-0.0097, -1.118, 0.2921], lowered: [-0.0127, -4.4036, 0.1243] },
	// Example of another model with a movable ramp:
	// [GetHashKey('flatbed3')]: { default: [0.0, 0.9, 0.6], lowered: [0.0, -3.8, 0.8], stateKey: 'bedLowered' },
};

// All labels and notifications are defined below.
Config.Locales = {
	rope: 'Towrope',
	cancel: 'Cancel',
	remove: 'Remove',
	attachCable: 'Attach Cable',
	keyIndicator: '[~b~E~s~] ',
	ropeTurnedOn: 'Winch ~b~turned on~s~.',
	ropeTurnedOff: 'Winch ~b~turned off~s~.',
	vehicleIsAttached: '~r~Cannot attach the rope to a vehicle that is already attached to another object.',

	// Winch mode (target option, used from outside the vehicle). The ~INPUT_...~ icons follow the default keys in Config.Winch.Keys, edit them if you change the keys.
	winchUse: 'Use Winch',
	winchStop: 'Stop Winch',
	winchStarted: 'Winch mode ~b~active~s~.',
	winchStopped: 'Winch mode ~b~stopped~s~.',
	winchHelp: 'Hold ~INPUT_CELLPHONE_UP~ to pull, \n ~INPUT_CELLPHONE_DOWN~ to release \n ~INPUT_CELLPHONE_LEFT~ ~INPUT_CELLPHONE_RIGHT~ to steer the towed vehicle \n ~INPUT_CONTEXT~ attach to the bed \n ~INPUT_VEH_DUCK~ stop',
	winchPulling: 'Winch: ~g~pulling',
	winchReleasing: 'Winch: ~y~releasing',
	winchIdle: 'Winch: ~c~idle',
};

// The minimum and maximum rope length, recommendation is to keep this as is.
Config.MaxRopeLength = 25.0;
Config.MinimumRopeLength = 0.5;

// Winch mode: with a rope already attached to a vehicle, a target option on the tow vehicle allows controlling the winch from outside the vehicle.
// Hold 'pull' to shorten the rope, hold 'release' to lengthen it (up to Config.MaxRopeLength), 'left'/'right' steer the towed vehicle.
Config.Winch = {
	Enabled: true,
	TargetDistance: 3.5,        // Target interaction distance.
	MaxUseDistance: 15.0,       // Winch mode ends when the player is further away than this from the tow vehicle.
	Keys: {
		pull: 172,              // Arrow Up
		release: 173,           // Arrow Down
		left: 174,              // Arrow Left
		right: 175,             // Arrow Right
		attach: 38,            // E key: attaches the towed vehicle to the flatbed bed and removes the rope
		exit: 73,               // X key
	},
	MaxSteerAngle: 40.0,        // Maximum steering angle (degrees) of the towed vehicle.
	SteerSpeed: 45.0,           // Steering speed in degrees per second.
	InvertSteer: false,         // Set to true if the wheels turn the opposite way of the pressed key.
	SwitchDelay: 400,           // Pause (ms) between switching from pulling to releasing, so the rope length can sync between clients.
};
