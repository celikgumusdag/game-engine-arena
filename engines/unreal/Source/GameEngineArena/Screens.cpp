#include "Screens.h"

#include "Bench.h"
#include "Brushes/SlateRoundedBoxBrush.h"
#include "Engine/Texture2D.h"
#include "InputCoreTypes.h"
#include "Look.h"
#include "Rendering/DrawElements.h"
#include "Styling/SlateTypes.h"
#include "Styling/StyleDefaults.h"
#include "Widgets/Input/SButton.h"
#include "Widgets/Layout/SBorder.h"
#include "Widgets/SCanvas.h"
#include "Widgets/Text/STextBlock.h"

namespace
{
	FSlateRoundedBoxBrush RoundedBox(const TCHAR* Color)
	{
		const FLook& Look = FLook::Get();
		return FSlateRoundedBoxBrush(Look.Color(Color), static_cast<float>(Look.Number(TEXT("board"), TEXT("radius"))));
	}

	FButtonStyle MakeStyle(const TCHAR* Color, const TCHAR* HoverColor)
	{
		return FButtonStyle()
			.SetNormal(RoundedBox(Color))
			.SetHovered(RoundedBox(HoverColor))
			.SetPressed(RoundedBox(HoverColor))
			.SetNormalPadding(FMargin(0))
			.SetPressedPadding(FMargin(0));
	}

	const FButtonStyle& ButtonStyle()
	{
		static const FButtonStyle Style = MakeStyle(TEXT("button"), TEXT("buttonHover"));
		return Style;
	}

	const FButtonStyle& CellStyle()
	{
		static const FButtonStyle Style = MakeStyle(TEXT("cell"), TEXT("cellHover"));
		return Style;
	}

	void AddText(const TSharedRef<SCanvas>& Canvas, double Middle, const TAttribute<FText>& Text, const TCHAR* Size,
		const TCHAR* Color = TEXT("text"), bool bBold = false)
	{
		Canvas->AddSlot()
			.Position(FVector2D(0, Middle - 60))
			.Size(FVector2D(FLook::Block, 120))
			.VAlign(VAlign_Fill)
			.HAlign(HAlign_Fill)
			[
				SNew(SBorder)
				.BorderImage(FStyleDefaults::GetNoBrush())
				.Visibility(EVisibility::HitTestInvisible)
				.HAlign(HAlign_Center)
				.VAlign(VAlign_Center)
				[
					SNew(STextBlock)
					.Text(Text)
					.Font(FLook::Get().Font(Size, bBold))
					.ColorAndOpacity(FLook::Get().Color(Color))
				]
			];
	}

	/// The buttons never take the focus, so that the keys keep reaching the screen.
	void AddButton(const TSharedRef<SCanvas>& Canvas, FVector2D Position, FVector2D Size, const TCHAR* Label, TFunction<void()> Pressed)
	{
		Canvas->AddSlot()
			.Position(Position)
			.Size(Size)
			[
				SNew(SButton)
				.ButtonStyle(&ButtonStyle())
				.IsFocusable(false)
				.ClickMethod(EButtonClickMethod::MouseDown)
				.HAlign(HAlign_Center)
				.VAlign(VAlign_Center)
				.OnClicked_Lambda([Pressed = MoveTemp(Pressed)]
				{
					Pressed();
					return FReply::Handled();
				})
				[
					SNew(STextBlock)
					.Text(FText::FromString(Label))
					.Font(FLook::Get().Font(TEXT("button")))
					.ColorAndOpacity(FLook::Get().Color(TEXT("text")))
				]
			];
	}

	double BoardNumber(const TCHAR* Name)
	{
		return FLook::Get().Number(TEXT("board"), Name);
	}

	FVector2D CellPosition(int32 Cell)
	{
		const double Pitch = BoardNumber(TEXT("cell")) + BoardNumber(TEXT("gap"));
		return FVector2D(BoardNumber(TEXT("x")) + Cell % 3 * Pitch, BoardNumber(TEXT("y")) + Cell / 3 * Pitch);
	}

	FVector2D CellCenter(int32 Cell)
	{
		return CellPosition(Cell) + FVector2D(BoardNumber(TEXT("cell")) / 2);
	}

	/// How far an animation is, from 0 to 1. The time is in milliseconds.
	double Progress(double Began, const TCHAR* Time)
	{
		return FMath::Clamp((FPlatformTime::Seconds() - Began) * 1000 / FLook::Get().Number(TEXT("time"), Time), 0.0, 1.0);
	}

	FSlateBrush MarkBrush(Arena::ECell Player)
	{
		FSlateBrush Brush;
		Brush.SetResourceObject(FLook::Get().Texture(Player));
		Brush.ImageSize = FVector2D(BoardNumber(TEXT("mark")));
		return Brush;
	}
}

void SMenuScreen::Construct(const FArguments& InArgs)
{
	const TSharedRef<SCanvas> Canvas = SNew(SCanvas);
	AddText(Canvas, 129, FText::FromString(TEXT("Tic Tac Toe")), TEXT("title"), TEXT("text"), true);
	AddText(Canvas, 189, FText::FromString(TEXT("Unreal Engine ") + Bench::EngineVersion()), TEXT("small"), TEXT("muted"));

	const FVector2D Size(360, 76);
	const FOnMode OnMode = InArgs._OnMode;
	AddButton(Canvas, FVector2D(180, 250), Size, TEXT("Two players"), [OnMode] { OnMode.ExecuteIfBound(Arena::EMode::TwoPlayers); });
	AddButton(Canvas, FVector2D(180, 342), Size, TEXT("Easy"), [OnMode] { OnMode.ExecuteIfBound(Arena::EMode::Easy); });
	AddButton(Canvas, FVector2D(180, 434), Size, TEXT("Hard"), [OnMode] { OnMode.ExecuteIfBound(Arena::EMode::Hard); });
	const FSimpleDelegate OnStress = InArgs._OnStress;
	AddButton(Canvas, FVector2D(180, 556), Size, TEXT("Stress test"), [OnStress] { OnStress.ExecuteIfBound(); });
	ChildSlot[Canvas];
}

void SBoardScreen::Construct(const FArguments& InArgs)
{
	Match = Arena::FMatch(InArgs._Mode);
	OnMenu = InArgs._OnMenu;
	BrushX = MarkBrush(Arena::ECell::X);
	BrushO = MarkBrush(Arena::ECell::O);

	const TSharedRef<SCanvas> Canvas = SNew(SCanvas);
	AddText(Canvas, 47, TAttribute<FText>::CreateLambda([this] { return FText::FromString(ANSI_TO_TCHAR(Match.GetStatus())); }), TEXT("status"));
	for (int32 Cell = 0; Cell < 9; ++Cell)
	{
		Canvas->AddSlot()
			.Position(CellPosition(Cell))
			.Size(FVector2D(BoardNumber(TEXT("cell"))))
			[
				SNew(SButton)
				.ButtonStyle(&CellStyle())
				.IsFocusable(false)
				.ClickMethod(EButtonClickMethod::MouseDown)
				.OnClicked_Lambda([this, Cell]
				{
					Press(Cell);
					return FReply::Handled();
				})
			];
	}
	AddButton(Canvas, FVector2D(100, 632), FVector2D(252, 64), TEXT("Menu"), [this] { OnMenu.ExecuteIfBound(); });
	AddButton(Canvas, FVector2D(368, 632), FVector2D(252, 64), TEXT("Play again"), [this] { Restart(); });
	ChildSlot[Canvas];
}

FReply SBoardScreen::OnKeyDown(const FGeometry& Geometry, const FKeyEvent& Event)
{
	static const FKey Keys[] = {EKeys::One, EKeys::Two, EKeys::Three, EKeys::Four, EKeys::Five, EKeys::Six, EKeys::Seven, EKeys::Eight, EKeys::Nine};
	if (Event.GetKey() == EKeys::Escape)
	{
		OnMenu.ExecuteIfBound();
		return FReply::Handled();
	}
	for (int32 Cell = 0; Cell < 9; ++Cell)
	{
		if (Event.GetKey() == Keys[Cell])
		{
			Press(Cell);
			return FReply::Handled();
		}
	}
	return SCompoundWidget::OnKeyDown(Geometry, Event);
}

void SBoardScreen::Press(int32 Cell)
{
	if (!Match.Play(Cell))
	{
		return;
	}
	ShowMove(Cell);
	if (Match.IsComputerTurn())
	{
		const float Seconds = static_cast<float>(FLook::Get().Number(TEXT("time"), TEXT("computer")) / 1000);
		Waiting = RegisterActiveTimer(Seconds, FWidgetActiveTimerDelegate::CreateSP(this, &SBoardScreen::Answer));
	}
}

EActiveTimerReturnType SBoardScreen::Answer(double, float)
{
	const int32 Cell = Match.PlayComputer();
	if (Cell >= 0)
	{
		ShowMove(Cell);
	}
	return EActiveTimerReturnType::Stop;
}

void SBoardScreen::ShowMove(int32 Cell)
{
	PlacedAt[Cell] = FPlatformTime::Seconds();
	if (Match.IsOver())
	{
		FinishedAt = PlacedAt[Cell];
	}
	RegisterActiveTimer(0, FWidgetActiveTimerDelegate::CreateSP(this, &SBoardScreen::Animate));
}

/// Draws again on every frame until the mark and the line have grown.
EActiveTimerReturnType SBoardScreen::Animate(double, float)
{
	Invalidate(EInvalidateWidgetReason::Paint);
	double Newest = 0;
	for (const double Began : PlacedAt)
	{
		Newest = FMath::Max(Newest, Began);
	}
	const bool bMoving = Progress(Newest, TEXT("mark")) < 1 || (Match.IsOver() && Progress(FinishedAt, TEXT("line")) < 1);
	return bMoving ? EActiveTimerReturnType::Continue : EActiveTimerReturnType::Stop;
}

void SBoardScreen::Restart()
{
	// Drops a computer move that was still waiting.
	if (const TSharedPtr<FActiveTimerHandle> Timer = Waiting.Pin())
	{
		UnRegisterActiveTimer(Timer.ToSharedRef());
	}
	Match.Restart();
	Invalidate(EInvalidateWidgetReason::Paint);
}

int32 SBoardScreen::OnPaint(const FPaintArgs& Args, const FGeometry& Geometry, const FSlateRect& CullingRect,
	FSlateWindowElementList& Elements, int32 Layer, const FWidgetStyle& Style, bool bParentEnabled) const
{
	Layer = SCompoundWidget::OnPaint(Args, Geometry, CullingRect, Elements, Layer, Style, bParentEnabled) + 1;
	for (int32 Cell = 0; Cell < 9; ++Cell)
	{
		const Arena::ECell Player = Match.GetBoard()[Cell];
		if (Player == Arena::ECell::None)
		{
			continue;
		}
		// Grows a little too far and comes back.
		const double Left = 1 - Progress(PlacedAt[Cell], TEXT("mark"));
		const double Grown = FMath::Max(0.0, 1 - 2.7 * Left * Left * Left + 1.7 * Left * Left);
		const FVector2D Size(BoardNumber(TEXT("mark")) * Grown);
		FSlateDrawElement::MakeBox(Elements, Layer,
			Geometry.ToPaintGeometry(Size, FSlateLayoutTransform(CellCenter(Cell) - Size / 2)),
			Player == Arena::ECell::X ? &BrushX : &BrushO);
	}

	if (const std::optional<Arena::FLine>& Line = Match.GetResult().Line)
	{
		const FVector2D From = CellCenter((*Line)[0]);
		const FVector2D To = FMath::Lerp(From, CellCenter((*Line)[2]), Progress(FinishedAt, TEXT("line")));
		const float Thickness = static_cast<float>(BoardNumber(TEXT("line")));
		const FLinearColor Color = FLook::Get().Color(TEXT("line"));
		FSlateDrawElement::MakeLines(Elements, ++Layer, Geometry.ToPaintGeometry(), TArray<FVector2f>{FVector2f(From), FVector2f(To)},
			ESlateDrawEffect::None, Color, true, Thickness * Geometry.Scale);
		// Round ends, like in the other engines.
		static const FSlateRoundedBoxBrush End(FLinearColor::White, Thickness / 2);
		for (const FVector2D& Place : {From, To})
		{
			FSlateDrawElement::MakeBox(Elements, Layer,
				Geometry.ToPaintGeometry(FVector2D(Thickness), FSlateLayoutTransform(Place - FVector2D(Thickness / 2))),
				&End, ESlateDrawEffect::None, Color);
		}
	}
	return Layer;
}

void SStressScreen::Construct(const FArguments& InArgs)
{
	bHasMenu = InArgs._HasMenu;
	OnMenu = InArgs._OnMenu;
	static const FSlateRoundedBoxBrush Panel = RoundedBox(TEXT("cell"));

	const TSharedRef<SCanvas> Canvas = SNew(SCanvas);
	Canvas->AddSlot()
		.Position(FVector2D(160, 16))
		.Size(FVector2D(400, 72))
		[
			SNew(SBorder).BorderImage(&Panel)
		];
	AddText(Canvas, 52, InArgs._Text, TEXT("button"));
	if (bHasMenu)
	{
		AddButton(Canvas, FVector2D(234, 632), FVector2D(252, 64), TEXT("Menu"), [this] { OnMenu.ExecuteIfBound(); });
	}
	ChildSlot[Canvas];
}

FReply SStressScreen::OnKeyDown(const FGeometry& Geometry, const FKeyEvent& Event)
{
	if (bHasMenu && Event.GetKey() == EKeys::Escape)
	{
		OnMenu.ExecuteIfBound();
		return FReply::Handled();
	}
	return SCompoundWidget::OnKeyDown(Geometry, Event);
}
