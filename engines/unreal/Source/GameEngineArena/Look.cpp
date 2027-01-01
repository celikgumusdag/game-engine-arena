#include "Look.h"

#include "Dom/JsonObject.h"
#include "Engine/Texture2D.h"
#include "Fonts/CompositeFont.h"
#include "ImageUtils.h"
#include "Misc/FileHelper.h"
#include "Misc/Paths.h"
#include "Serialization/JsonReader.h"
#include "Serialization/JsonSerializer.h"

namespace
{
	FString SharedFile(const TCHAR* Name)
	{
		return FPaths::ConvertRelativePathToFull(FPaths::ProjectContentDir() / TEXT("Shared") / Name);
	}

	UTexture2D* LoadTexture(const TCHAR* Name)
	{
		UTexture2D* Texture = FImageUtils::ImportFileAsTexture2D(SharedFile(Name));
		check(Texture);
		// Used until the game ends, and nothing else refers to it.
		Texture->AddToRoot();
		return Texture;
	}

	TSharedPtr<const FCompositeFont> LoadFont(const TCHAR* Name)
	{
		return MakeShared<FStandaloneCompositeFont>(NAME_None, SharedFile(Name), EFontHinting::Default, EFontLoadingPolicy::LazyLoad);
	}
}

const FLook& FLook::Get()
{
	static const FLook Look;
	return Look;
}

FLook::FLook()
	: Medium(LoadFont(TEXT("Rubik-Medium.ttf")))
	, Bold(LoadFont(TEXT("Rubik-Bold.ttf")))
	, TextureX(LoadTexture(TEXT("x.png")))
	, TextureO(LoadTexture(TEXT("o.png")))
{
	FString Text;
	verify(FFileHelper::LoadFileToString(Text, *SharedFile(TEXT("theme.json"))));
	verify(FJsonSerializer::Deserialize(TJsonReaderFactory<>::Create(Text), Theme));
}

FLinearColor FLook::Color(const TCHAR* Name) const
{
	return FLinearColor(FColor::FromHex(Theme->GetObjectField(TEXT("colors"))->GetStringField(Name)));
}

double FLook::Number(const TCHAR* Group, const TCHAR* Name) const
{
	return Theme->GetObjectField(Group)->GetNumberField(Name);
}

FVector2D FLook::Range(const TCHAR* Name) const
{
	const TArray<TSharedPtr<FJsonValue>>& Ends = Theme->GetObjectField(TEXT("stress"))->GetArrayField(Name);
	return FVector2D(Ends[0]->AsNumber(), Ends[1]->AsNumber());
}

Arena::FStressSettings FLook::StressSettings() const
{
	Arena::FStressSettings Settings;
	Settings.Start = static_cast<int>(Number(TEXT("stress"), TEXT("start")));
	Settings.Growth = Number(TEXT("stress"), TEXT("growth"));
	Settings.Warmup = Number(TEXT("stress"), TEXT("warmup"));
	Settings.Step = Number(TEXT("stress"), TEXT("step"));
	Settings.Limit = Number(TEXT("stress"), TEXT("limit"));
	Settings.Tries = static_cast<int>(Number(TEXT("stress"), TEXT("tries")));
	return Settings;
}

FSlateFontInfo FLook::Font(const TCHAR* Size, bool bBold) const
{
	// Slate counts font sizes in points.
	return FSlateFontInfo(bBold ? Bold : Medium, static_cast<float>(Number(TEXT("text"), Size) * 72 / 96));
}
