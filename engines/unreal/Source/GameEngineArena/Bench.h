#pragma once

#include "CoreMinimal.h"
#include "Logic/StressMeter.h"

/// Talks to the measuring script through two environment variables:
///   ARENA_MODE    ready: write ready.json once the menu is on screen
///                 stress: run the stress test, write stress.json and quit
///   ARENA_OUTPUT  the folder for those files
namespace Bench
{
	bool IsReady();
	bool IsStress();
	FString EngineVersion();
	void SaveReady();
	void SaveStress(const TArray<int32>& Scores, const Arena::FStressMeter& LastRun);
}
