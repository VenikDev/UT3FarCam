class UTFarCamSettings extends Object
	config(FarCam);

var config float VehicleCameraScale;
var config float OnFootCameraScale;
var config float DefaultVehicleCameraScale;
var config float DefaultOnFootCameraScale;
var config float CameraScaleStep;
var config float MinCameraScale;
var config float MaxCameraScale;

static function float ClampCameraScale(float Scale)
{
	if (default.MinCameraScale > 0.0 && default.MaxCameraScale >= default.MinCameraScale)
	{
		return FClamp(Scale, default.MinCameraScale, default.MaxCameraScale);
	}
	return FClamp(Scale, 0.5, 4.0);
}

static function float GetCameraScale(bool bVehicle)
{
	local float SavedScale, StartingScale;

	if (bVehicle)
	{
		SavedScale = default.VehicleCameraScale;
		StartingScale = default.DefaultVehicleCameraScale > 0.0 ? default.DefaultVehicleCameraScale : 2.0;
	}
	else
	{
		SavedScale = default.OnFootCameraScale;
		StartingScale = default.DefaultOnFootCameraScale > 0.0 ? default.DefaultOnFootCameraScale : 1.0;
	}

	return ClampCameraScale(SavedScale > 0.0 ? SavedScale : StartingScale);
}

static function float GetCameraScaleStep()
{
	return default.CameraScaleStep > 0.0 ? default.CameraScaleStep : 0.1;
}

defaultproperties
{
	DefaultVehicleCameraScale=2.0
	DefaultOnFootCameraScale=1.0
	CameraScaleStep=0.1
	MinCameraScale=0.5
	MaxCameraScale=4.0
}
