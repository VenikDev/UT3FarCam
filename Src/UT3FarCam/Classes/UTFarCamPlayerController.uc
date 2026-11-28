class UTFarCamPlayerController extends UTPlayerController;

simulated function int GetVehicleCameraSeat(Actor CameraTarget, out UTVehicle CameraVehicle)
{
	local UTWeaponPawn Passenger;
	local int SeatIndex;

	Passenger = UTWeaponPawn(CameraTarget);
	if (Passenger != None)
	{
		CameraVehicle = Passenger.MyVehicle;
		SeatIndex = Passenger.MySeatIndex;
		if (SeatIndex <= 0)
		{
			return INDEX_NONE;
		}
	}
	else
	{
		CameraVehicle = UTVehicle(CameraTarget);
		SeatIndex = 0;
	}

	if (CameraVehicle == None || SeatIndex >= CameraVehicle.Seats.Length)
	{
		return INDEX_NONE;
	}
	return SeatIndex;
}

simulated event GetPlayerViewPoint(out vector POVLocation, out rotator POVRotation)
{
	local UTVehicle CameraVehicle;
	local UTPawn CameraPawn;
	local int SeatIndex;
	local float Scale, SavedSeatOffset, SavedScale, SavedCurrentScale;

	if (IsLocalPlayerController())
	{
		Scale = class'UTFarCamSettings'.static.GetCameraScale(true);
		SeatIndex = GetVehicleCameraSeat(ViewTarget, CameraVehicle);
		if (SeatIndex != INDEX_NONE && Scale != 1.0)
		{
			// Scale the seat offset before the stock camera sweeps for obstructions.
			// Some vehicle modes override SeatCameraScale during that calculation.
			SavedSeatOffset = CameraVehicle.Seats[SeatIndex].CameraOffset;
			CameraVehicle.Seats[SeatIndex].CameraOffset = SavedSeatOffset * Scale;
			Super.GetPlayerViewPoint(POVLocation, POVRotation);
			CameraVehicle.Seats[SeatIndex].CameraOffset = SavedSeatOffset;
			return;
		}

		Scale = class'UTFarCamSettings'.static.GetCameraScale(false);
		CameraPawn = UTPawn(ViewTarget);
		if (CameraPawn != None && Scale != 1.0 && bBehindView && !CameraPawn.bWinnerCam)
		{
			SavedScale = CameraPawn.CameraScale;
			SavedCurrentScale = CameraPawn.CurrentCameraScale;
			CameraPawn.CameraScale = SavedScale * Scale;
			CameraPawn.CurrentCameraScale = SavedCurrentScale * Scale;
			Super.GetPlayerViewPoint(POVLocation, POVRotation);
			CameraPawn.CameraScale = SavedScale;
			// Preserve smoothing in the pawn's original units.
			if (CameraPawn.CurrentCameraScale != SavedCurrentScale * Scale)
			{
				SavedCurrentScale = CameraPawn.CurrentCameraScale / Scale;
			}
			CameraPawn.CurrentCameraScale = SavedCurrentScale;
			return;
		}
	}

	Super.GetPlayerViewPoint(POVLocation, POVRotation);
}

exec function AdjustCameraScale(bool bMoveCameraIn)
{
	local UTVehicle DrivenVehicle;
	local int SeatIndex;
	local float CurrentScale, Step;

	SeatIndex = GetVehicleCameraSeat(Pawn, DrivenVehicle);
	if (Pawn != ViewTarget || SeatIndex == INDEX_NONE || UTStealthVehicle(DrivenVehicle) != None
		|| DrivenVehicle.Seats[SeatIndex].CameraOffset == 0.0)
	{
		Super.AdjustCameraScale(bMoveCameraIn);
		return;
	}

	CurrentScale = class'UTFarCamSettings'.static.GetCameraScale(true);
	Step = class'UTFarCamSettings'.static.GetCameraScaleStep();
	SetVehicleCameraScale(CurrentScale + (bMoveCameraIn ? -Step : Step));
}

exec function SetVehicleCameraScale(float NewScale)
{
	NewScale = class'UTFarCamSettings'.static.ClampCameraScale(NewScale);
	if (NewScale != class'UTFarCamSettings'.default.VehicleCameraScale)
	{
		class'UTFarCamSettings'.default.VehicleCameraScale = NewScale;
		class'UTFarCamSettings'.static.StaticSaveConfig();
	}
	ClientMessage("FarCam: vehicle camera distance x" $ string(NewScale));
}

exec function SetOnFootCameraScale(float NewScale)
{
	NewScale = class'UTFarCamSettings'.static.ClampCameraScale(NewScale);
	if (NewScale != class'UTFarCamSettings'.default.OnFootCameraScale)
	{
		class'UTFarCamSettings'.default.OnFootCameraScale = NewScale;
		class'UTFarCamSettings'.static.StaticSaveConfig();
	}
	ClientMessage("FarCam: on-foot camera distance x" $ string(NewScale));
}
