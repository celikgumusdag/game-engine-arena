#include "StressTest.h"

#include "Bench.h"
#include "Camera/CameraActor.h"
#include "Camera/CameraComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/GameViewportClient.h"
#include "Engine/StaticMesh.h"
#include "Engine/Texture2D.h"
#include "Engine/World.h"
#include "GameFramework/PlayerController.h"
#include "Look.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "TextureResource.h"
#include "UObject/ConstructorHelpers.h"

namespace
{
	/// The engine's plane is 100 units wide.
	constexpr double PlaneSize = 100;

	/// Paper2D's material shows one texture as it is, without light.
	const FName TextureParameter(TEXT("SpriteTexture"));
}

AStressMark::AStressMark()
{
	PrimaryActorTick.bCanEverTick = true;
	Square = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Square"));
	Square->SetCollisionEnabled(ECollisionEnabled::NoCollision);
	Square->SetCastShadow(false);
	Square->SetMobility(EComponentMobility::Movable);
	RootComponent = Square;
}

void AStressMark::Prepare(UStaticMesh* Mesh, UMaterialInterface* Material, const FRandomStream& Random, const FVector2D& InEdge)
{
	const FLook& Look = FLook::Get();
	Edge = InEdge;
	Square->SetStaticMesh(Mesh);
	Square->SetMaterial(0, Material);
	const double Scale = Look.Number(TEXT("stress"), TEXT("size")) / PlaneSize;
	SetActorScale3D(FVector(Scale, Scale, 1));
	SetActorLocation(FVector(Random.FRandRange(-Edge.Y, Edge.Y), Random.FRandRange(-Edge.X, Edge.X), 0));

	const FVector2D Speeds = Look.Range(TEXT("speed"));
	const FVector2D Spins = Look.Range(TEXT("spin"));
	const double Direction = Random.FRandRange(0.f, UE_TWO_PI);
	Speed = FVector(FMath::Sin(Direction), FMath::Cos(Direction), 0) * Random.FRandRange(Speeds.X, Speeds.Y);
	Spin = Random.FRandRange(Spins.X, Spins.Y);
}

void AStressMark::Tick(float Seconds)
{
	Super::Tick(Seconds);
	const FVector Place = GetActorLocation() + Speed * Seconds;
	// Turn toward the inside instead of flipping, so that a mark never sticks to an edge.
	if (FMath::Abs(Place.X) > Edge.Y)
	{
		Speed.X = -FMath::Sign(Place.X) * FMath::Abs(Speed.X);
	}
	if (FMath::Abs(Place.Y) > Edge.X)
	{
		Speed.Y = -FMath::Sign(Place.Y) * FMath::Abs(Speed.Y);
	}
	SetActorLocationAndRotation(Place, GetActorRotation() + FRotator(0, Spin * Seconds, 0));
}

AStressTest::AStressTest()
{
	PrimaryActorTick.bCanEverTick = true;
	// Found here, so that packaging knows about them.
	static ConstructorHelpers::FObjectFinder<UStaticMesh> PlaneFinder(TEXT("/Engine/BasicShapes/Plane.Plane"));
	static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(
		TEXT("/Paper2D/TranslucentUnlitSpriteMaterial.TranslucentUnlitSpriteMaterial"));
	Plane = PlaneFinder.Object;
	SpriteMaterial = MaterialFinder.Object;
}

void AStressTest::BeginPlay()
{
	Super::BeginPlay();
	const FLook& Look = FLook::Get();
	for (const Arena::ECell Player : {Arena::ECell::X, Arena::ECell::O})
	{
		UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(SpriteMaterial, this);
		Material->SetTextureParameterValue(TextureParameter, Look.Texture(Player));
		Materials.Add(Material);
	}

	Camera = GetWorld()->SpawnActor<ACameraActor>(FVector(0, 0, 500), FRotator(-90, 0, 0));
	UCameraComponent* View = Camera->GetCameraComponent();
	View->SetProjectionMode(ECameraProjectionMode::Orthographic);
	// The colors go to the screen as they are. The engine's show flags would do this too, but a release
	// build ignores them.
	FPostProcessSettings& Picture = View->PostProcessSettings;
	Picture.bOverride_AutoExposureMethod = true;
	Picture.AutoExposureMethod = AEM_Manual;
	Picture.bOverride_AutoExposureApplyPhysicalCameraExposure = true;
	Picture.AutoExposureApplyPhysicalCameraExposure = false;
	Picture.bOverride_AutoExposureBias = true;
	Picture.AutoExposureBias = 0;
	Picture.bOverride_VignetteIntensity = true;
	Picture.VignetteIntensity = 0;
	Picture.bOverride_ToneCurveAmount = true;
	Picture.ToneCurveAmount = 0;
	Picture.bOverride_ExpandGamut = true;
	Picture.ExpandGamut = 0;
	Picture.bOverride_BlueCorrection = true;
	Picture.BlueCorrection = 0;
}

/// Right after the start, the window may have no size yet and the player may still get another view. So
/// the test only starts when both are right, and starts again when the window changes.
bool AStressTest::ShowScene()
{
	APlayerController* Player = GetWorld()->GetFirstPlayerController();
	FVector2D Size;
	GEngine->GameViewport->GetViewportSize(Size);
	if (!Player || Size.GetMin() < 1)
	{
		return false;
	}
	if (Player->GetViewTarget() != Camera)
	{
		Player->SetViewTarget(Camera);
	}
	if (Size == Window)
	{
		return true;
	}
	Window = Size;
	Edge = Window / Window.GetMin() * FLook::Block / 2;
	UCameraComponent* View = Camera->GetCameraComponent();
	View->SetOrthoWidth(static_cast<float>(Edge.X * 2));
	// Tied to the shape of the window. Otherwise the width would follow from the height.
	View->SetAspectRatio(static_cast<float>(Edge.X / Edge.Y));
	View->SetConstraintAspectRatio(true);
	if (Background)
	{
		Background->Destroy();
	}
	AddBackground();
	StartRun();
	return true;
}

void AStressTest::EndPlay(const EEndPlayReason::Type Reason)
{
	RemoveMarks();
	if (Background)
	{
		Background->Destroy();
	}
	if (Camera)
	{
		Camera->Destroy();
	}
	Super::EndPlay(Reason);
}

/// One large square behind the marks, because an empty world is black.
void AStressTest::AddBackground()
{
	UTexture2D* Texture = UTexture2D::CreateTransient(1, 1, PF_B8G8R8A8);
	const FColor Color = FLook::Get().Color(TEXT("background")).ToFColor(true);
	FTexture2DMipMap& Mip = Texture->GetPlatformData()->Mips[0];
	FMemory::Memcpy(Mip.BulkData.Lock(LOCK_READ_WRITE), &Color, sizeof(Color));
	Mip.BulkData.Unlock();
	Texture->UpdateResource();

	UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(SpriteMaterial, this);
	Material->SetTextureParameterValue(TextureParameter, Texture);
	Materials.Add(Material);
	Background = GetWorld()->SpawnActor<AStressMark>();
	Background->Prepare(Plane, Material, Random, Edge);
	Background->SetActorTickEnabled(false);
	// Drawn first. By distance alone it would cover the marks far from the middle.
	Background->FindComponentByClass<UStaticMeshComponent>()->SetTranslucentSortPriority(-1);
	Background->SetActorLocation(FVector(0, 0, -100));
	Background->SetActorScale3D(FVector(Edge.GetMax() * 3 / PlaneSize, Edge.GetMax() * 3 / PlaneSize, 1));
}

void AStressTest::StartRun()
{
	RemoveMarks();
	Random.Initialize(Scores.Num() + 1);
	Meter = MakeUnique<Arena::FStressMeter>(FLook::Get().StressSettings());
	LastFrame = FPlatformTime::Seconds();
	AddMarks();
}

void AStressTest::AddMarks()
{
	while (Marks.Num() < Meter->GetCount())
	{
		AStressMark* Mark = GetWorld()->SpawnActor<AStressMark>();
		Mark->Prepare(Plane, Materials[Marks.Num() % 2], Random, Edge);
		Marks.Add(Mark);
	}
}

void AStressTest::RemoveMarks()
{
	for (AStressMark* Mark : Marks)
	{
		if (Mark)
		{
			Mark->Destroy();
		}
	}
	Marks.Empty();
}

void AStressTest::Tick(float Seconds)
{
	Super::Tick(Seconds);
	if (!ShowScene() || Meter->IsDone())
	{
		return;
	}
	const double Now = FPlatformTime::Seconds();
	Meter->AddFrame((Now - LastFrame) * 1000);
	LastFrame = Now;
	if (!Meter->IsDone())
	{
		AddMarks();
		return;
	}
	Scores.Add(Meter->GetScore());
	if (!Bench::IsStress())
	{
		return;
	}
	if (Scores.Num() < static_cast<int32>(FLook::Get().Number(TEXT("stress"), TEXT("runs"))))
	{
		StartRun();
		return;
	}
	Bench::SaveStress(Scores, *Meter);
	FPlatformMisc::RequestExit(false);
}

FText AStressTest::GetStatus() const
{
	if (!Meter)
	{
		return FText::GetEmpty();
	}
	if (Meter->GetFps().empty())
	{
		return FText::FromString(FString::Printf(TEXT("%d marks"), Marks.Num()));
	}
	const int32 Fps = Meter->GetFps().back();
	return FText::FromString(Meter->IsDone()
		? FString::Printf(TEXT("Score: %d, %d fps at %d"), Meter->GetScore(), Fps, Meter->GetCount())
		: FString::Printf(TEXT("%d marks, %d fps"), Marks.Num(), Fps));
}
