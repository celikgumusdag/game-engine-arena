#pragma once

#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "Logic/Match.h"
#include "ArenaGameMode.generated.h"

class AStressTest;
class SWidget;

/// Starts the game and switches between its screens. The screens are Slate widgets.
UCLASS()
class AArenaGameMode : public AGameModeBase
{
	GENERATED_BODY()

public:
	AArenaGameMode();

	virtual void BeginPlay() override;
	virtual void EndPlay(const EEndPlayReason::Type Reason) override;

	void OpenMenu();
	void OpenBoard(Arena::EMode Mode);
	void OpenStress();

private:
	/// Replaces the screen that is open. A block is shown as a 720x720 square in the middle.
	void Open(const TSharedRef<SWidget>& Block, const TSharedPtr<SWidget>& Focus, bool bCoversWorld);
	void Close();

	TSharedPtr<SWidget> Screen;

	UPROPERTY()
	TObjectPtr<AStressTest> StressTest;
};
