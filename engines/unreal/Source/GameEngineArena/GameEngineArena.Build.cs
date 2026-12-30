using UnrealBuildTool;

public class GameEngineArena : ModuleRules
{
	public GameEngineArena(ReadOnlyTargetRules Target) : base(Target)
	{
		PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
		// Every file on its own, so that small helpers with the same name never meet.
		bUseUnity = false;
		PrivateDependencyModuleNames.AddRange(new[]
		{
			"Core", "CoreUObject", "Engine", "InputCore", "Json", "Slate", "SlateCore",
		});
	}
}
