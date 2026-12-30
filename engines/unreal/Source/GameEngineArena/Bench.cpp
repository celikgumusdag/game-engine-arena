#include "Bench.h"

#include "HAL/FileManager.h"
#include "HAL/PlatformMisc.h"
#include "Misc/EngineVersion.h"
#include "Misc/FileHelper.h"
#include "Misc/Paths.h"

namespace
{
	FString ReadMode()
	{
		return FPlatformMisc::GetEnvironmentVariable(TEXT("ARENA_MODE"));
	}

	void SaveFile(const TCHAR* Name, const FString& Json)
	{
		// Written under another name first, so that nobody reads half a file.
		const FString Path = FPlatformMisc::GetEnvironmentVariable(TEXT("ARENA_OUTPUT")) / Name;
		FFileHelper::SaveStringToFile(Json, *(Path + TEXT(".tmp")), FFileHelper::EEncodingOptions::ForceUTF8WithoutBOM);
		IFileManager::Get().Move(*Path, *(Path + TEXT(".tmp")));
	}
}

bool Bench::IsReady()
{
	return ReadMode() == TEXT("ready");
}

bool Bench::IsStress()
{
	return ReadMode() == TEXT("stress");
}

FString Bench::EngineVersion()
{
	const FEngineVersion& Version = FEngineVersion::Current();
	return FString::Printf(TEXT("%d.%d"), Version.GetMajor(), Version.GetMinor());
}

void Bench::SaveReady()
{
	SaveFile(TEXT("ready.json"), FString::Printf(TEXT("{\"engine\":\"%s\"}"), *EngineVersion()));
}

void Bench::SaveStress(const TArray<int32>& Scores)
{
	const FString List = FString::JoinBy(Scores, TEXT(","), [](int32 Score) { return FString::FromInt(Score); });
	SaveFile(TEXT("stress.json"), FString::Printf(TEXT("{\"engine\":\"%s\",\"scores\":[%s]}"), *EngineVersion(), *List));
}
