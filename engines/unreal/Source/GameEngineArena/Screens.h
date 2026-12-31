#pragma once

#include "CoreMinimal.h"
#include "Logic/Match.h"
#include "Styling/SlateBrush.h"
#include "Widgets/SCompoundWidget.h"

DECLARE_DELEGATE_OneParam(FOnMode, Arena::EMode);

/// Every screen fills a square of 720x720 and places its parts in pixels.
class SMenuScreen : public SCompoundWidget
{
public:
	SLATE_BEGIN_ARGS(SMenuScreen) {}
		SLATE_EVENT(FOnMode, OnMode)
		SLATE_EVENT(FSimpleDelegate, OnStress)
	SLATE_END_ARGS()

	void Construct(const FArguments& InArgs);
	virtual bool SupportsKeyboardFocus() const override { return true; }
};

/// The board. FMatch holds the rules; this widget shows them and passes on what is pressed.
class SBoardScreen : public SCompoundWidget
{
public:
	SLATE_BEGIN_ARGS(SBoardScreen) : _Mode(Arena::EMode::TwoPlayers) {}
		SLATE_ARGUMENT(Arena::EMode, Mode)
		SLATE_EVENT(FSimpleDelegate, OnMenu)
	SLATE_END_ARGS()

	SBoardScreen() : Match(Arena::EMode::TwoPlayers) {}

	void Construct(const FArguments& InArgs);
	virtual bool SupportsKeyboardFocus() const override { return true; }
	virtual FReply OnKeyDown(const FGeometry& Geometry, const FKeyEvent& Event) override;
	virtual int32 OnPaint(const FPaintArgs& Args, const FGeometry& Geometry, const FSlateRect& CullingRect,
		FSlateWindowElementList& Elements, int32 Layer, const FWidgetStyle& Style, bool bParentEnabled) const override;

private:
	void Press(int32 Cell);
	void ShowMove(int32 Cell);
	void Restart();
	EActiveTimerReturnType Answer(double Now, float Delta);
	EActiveTimerReturnType Animate(double Now, float Delta);

	Arena::FMatch Match;
	FSimpleDelegate OnMenu;
	FSlateBrush BrushX;
	FSlateBrush BrushO;
	/// When each mark and the line appeared, in seconds.
	double PlacedAt[9] = {};
	double FinishedAt = 0;
	TWeakPtr<FActiveTimerHandle> Waiting;
};

/// The panel and button in front of the stress test.
class SStressScreen : public SCompoundWidget
{
public:
	SLATE_BEGIN_ARGS(SStressScreen) : _HasMenu(true) {}
		SLATE_ATTRIBUTE(FText, Text)
		SLATE_ARGUMENT(bool, HasMenu)
		SLATE_EVENT(FSimpleDelegate, OnMenu)
	SLATE_END_ARGS()

	void Construct(const FArguments& InArgs);
	virtual bool SupportsKeyboardFocus() const override { return true; }
	virtual FReply OnKeyDown(const FGeometry& Geometry, const FKeyEvent& Event) override;

private:
	bool bHasMenu = true;
	FSimpleDelegate OnMenu;
};
