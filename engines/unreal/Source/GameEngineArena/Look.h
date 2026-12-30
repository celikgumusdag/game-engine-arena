#pragma once

#include "CoreMinimal.h"
#include "Fonts/SlateFontInfo.h"
#include "Logic/Rules.h"
#include "Logic/StressMeter.h"

class FJsonObject;
class UTexture2D;

/// The look and settings from Content/Shared, which every engine shares.
class FLook
{
public:
	/// Loads the files the first time it is used.
	static const FLook& Get();

	FLinearColor Color(const TCHAR* Name) const;
	double Number(const TCHAR* Group, const TCHAR* Name) const;
	/// The lowest or highest value of a range, such as the speed of a mark.
	FVector2D Range(const TCHAR* Name) const;
	Arena::FStressSettings StressSettings() const;

	/// A font at a size in pixels.
	FSlateFontInfo Font(const TCHAR* Size, bool bBold = false) const;
	UTexture2D* Texture(Arena::ECell Player) const { return Player == Arena::ECell::X ? TextureX : TextureO; }

	static constexpr float Block = 720;

private:
	FLook();

	TSharedPtr<FJsonObject> Theme;
	TSharedPtr<const FCompositeFont> Medium;
	TSharedPtr<const FCompositeFont> Bold;
	UTexture2D* TextureX;
	UTexture2D* TextureO;
};
