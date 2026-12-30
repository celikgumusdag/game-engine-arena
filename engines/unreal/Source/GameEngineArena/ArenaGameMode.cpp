#include "ArenaGameMode.h"

#include "Bench.h"
#include "Brushes/SlateColorBrush.h"
#include "Engine/Engine.h"
#include "Engine/GameViewportClient.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "Look.h"
#include "Screens.h"
#include "StressTest.h"
#include "TimerManager.h"
#include "Widgets/Images/SImage.h"
#include "Widgets/Layout/SBox.h"
#include "Widgets/Layout/SScaleBox.h"
#include "Widgets/SOverlay.h"

AArenaGameMode::AArenaGameMode()
{
	DefaultPawnClass = nullptr;
}

void AArenaGameMode::BeginPlay()
{
	Super::BeginPlay();
	// The same conditions as in the other engines: at most 60 frames per second.
	GEngine->SetMaxFPS(static_cast<float>(FLook::Get().Number(TEXT("stress"), TEXT("fps"))));
	if (Bench::IsStress())
	{
		OpenStress();
		return;
	}
	OpenMenu();
	if (Bench::IsReady())
	{
		// One frame to draw the menu, and one more to know that it was drawn.
		GetWorldTimerManager().SetTimerForNextTick([this]
		{
			GetWorldTimerManager().SetTimerForNextTick([] { Bench::SaveReady(); });
		});
	}
}

void AArenaGameMode::EndPlay(const EEndPlayReason::Type Reason)
{
	Close();
	Super::EndPlay(Reason);
}

void AArenaGameMode::OpenMenu()
{
	const TSharedRef<SWidget> Menu = SNew(SMenuScreen)
		.OnMode_Lambda([this](Arena::EMode Mode) { OpenBoard(Mode); })
		.OnStress_Lambda([this] { OpenStress(); });
	Open(Menu, Menu, true);
}

void AArenaGameMode::OpenBoard(Arena::EMode Mode)
{
	const TSharedRef<SWidget> Board = SNew(SBoardScreen)
		.Mode(Mode)
		.OnMenu_Lambda([this] { OpenMenu(); });
	Open(Board, Board, true);
}

void AArenaGameMode::OpenStress()
{
	Close();
	StressTest = GetWorld()->SpawnActor<AStressTest>();
	const TSharedRef<SWidget> Panel = SNew(SStressScreen)
		.Text_UObject(StressTest.Get(), &AStressTest::GetStatus)
		.HasMenu(!Bench::IsStress())
		.OnMenu_Lambda([this] { OpenMenu(); });
	Open(Panel, Panel, false);
}

void AArenaGameMode::Open(const TSharedRef<SWidget>& Block, const TSharedPtr<SWidget>& Focus, bool bCoversWorld)
{
	if (bCoversWorld)
	{
		Close();
	}
	static const FSlateColorBrush Background(FLinearColor::White);
	Screen = SNew(SOverlay)
		+ SOverlay::Slot()
		[
			SNew(SImage)
			.Image(&Background)
			.ColorAndOpacity(FLook::Get().Color(TEXT("background")))
			.Visibility(bCoversWorld ? EVisibility::HitTestInvisible : EVisibility::Collapsed)
		]
		+ SOverlay::Slot().HAlign(HAlign_Fill).VAlign(VAlign_Fill)
		[
			SNew(SScaleBox).Stretch(EStretch::ScaleToFit)
			[
				SNew(SBox).WidthOverride(FLook::Block).HeightOverride(FLook::Block)
				[
					Block
				]
			]
		];
	GEngine->GameViewport->AddViewportWidgetContent(Screen.ToSharedRef());

	if (APlayerController* Player = GetWorld()->GetFirstPlayerController())
	{
		Player->SetShowMouseCursor(true);
		FInputModeUIOnly Input;
		Input.SetWidgetToFocus(Focus);
		Player->SetInputMode(Input);
	}
}

void AArenaGameMode::Close()
{
	if (Screen && GEngine && GEngine->GameViewport)
	{
		GEngine->GameViewport->RemoveViewportWidgetContent(Screen.ToSharedRef());
	}
	Screen.Reset();
	if (StressTest)
	{
		StressTest->Destroy();
		StressTest = nullptr;
	}
}
