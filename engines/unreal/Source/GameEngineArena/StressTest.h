#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "Logic/StressMeter.h"
#include "StressTest.generated.h"

class ACameraActor;
class UMaterialInstanceDynamic;
class UMaterialInterface;
class UStaticMesh;
class UStaticMeshComponent;

/// One mark of the stress test: a flat square with its own speed and spin.
/// The camera looks down, so the screen's right is +Y and its top is +X.
UCLASS()
class AStressMark : public AActor
{
	GENERATED_BODY()

public:
	AStressMark();

	void Prepare(UStaticMesh* Mesh, UMaterialInterface* Material, const FRandomStream& Random, const FVector2D& InEdge);
	virtual void Tick(float Seconds) override;

private:
	UPROPERTY()
	TObjectPtr<UStaticMeshComponent> Square;

	FVector2D Edge;
	FVector Speed;
	float Spin = 0;
};

/// Adds moving, spinning marks until frames take too long. Every mark is an actor of its own.
UCLASS()
class AStressTest : public AActor
{
	GENERATED_BODY()

public:
	AStressTest();

	virtual void BeginPlay() override;
	virtual void EndPlay(const EEndPlayReason::Type Reason) override;
	virtual void Tick(float Seconds) override;

	FText GetStatus() const;

private:
	bool ShowScene();
	void StartRun();
	void AddMarks();
	void RemoveMarks();
	void AddBackground();

	UPROPERTY()
	TObjectPtr<UStaticMesh> Plane;

	UPROPERTY()
	TObjectPtr<UMaterialInterface> SpriteMaterial;

	UPROPERTY()
	TObjectPtr<UMaterialInterface> OpaqueMaterial;

	UPROPERTY()
	TArray<TObjectPtr<UMaterialInstanceDynamic>> Materials;

	UPROPERTY()
	TArray<TObjectPtr<AStressMark>> Marks;

	UPROPERTY()
	TObjectPtr<ACameraActor> Camera;

	UPROPERTY()
	TObjectPtr<AStressMark> Background;

	TUniquePtr<Arena::FStressMeter> Meter;
	TArray<int32> Scores;
	FRandomStream Random;
	/// Half of the visible world, to the right and up.
	FVector2D Edge;
	FVector2D Window = FVector2D::ZeroVector;
	double LastFrame = 0;
};
