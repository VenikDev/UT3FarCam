class UTMutator_FarCam extends UTMutator;

function InitMutator(string Options, out string ErrorMessage)
{
	Super.InitMutator(Options, ErrorMessage);

	if (WorldInfo.Game != None && WorldInfo.Game.PlayerControllerClass == class'UTPlayerController')
	{
		WorldInfo.Game.PlayerControllerClass = class'UTFarCamPlayerController';
	}
}

defaultproperties
{
	GroupNames(0)="FARCAM"
	bExportMenuData=true
}
