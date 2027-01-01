#pragma once

#include <algorithm>
#include <cmath>
#include <vector>

namespace Arena
{
	struct FStressSettings
	{
		int Start = 0;
		double Growth = 0;
		double Warmup = 0;
		double Step = 0;
		double Limit = 0;
		/// A step that fails is repeated, because a hiccup of the computer is not the limit of the engine.
		int Tries = 1;
	};

	/// Decides how many marks the stress test shows, from the time each frame takes.
	class FStressMeter
	{
	public:
		explicit FStressMeter(const FStressSettings& InSettings)
			: Settings(InSettings), Warmup(InSettings.Warmup), Count(InSettings.Start) {}

		int GetCount() const { return Count; }
		int GetScore() const { return Score; }
		bool IsDone() const { return bDone; }
		double GetElapsed() const { return Elapsed; }
		/// The number of marks of every finished step, and the frames per second it reached.
		const std::vector<int>& GetCounts() const { return Counts; }
		const std::vector<int>& GetFps() const { return Fps; }

		void AddFrame(double Milliseconds)
		{
			if (bDone)
			{
				return;
			}
			if (Warmup > 0)
			{
				Warmup -= Milliseconds;
				return;
			}
			Frames.push_back(Milliseconds);
			Elapsed += Milliseconds;
			if (Elapsed < Settings.Step)
			{
				return;
			}
			std::sort(Frames.begin(), Frames.end());
			const double SlowestAllowed = Frames[static_cast<std::size_t>(std::ceil(Frames.size() * 0.95)) - 1];
			const int Reached = static_cast<int>(std::lround(Frames.size() * 1000 / Elapsed));
			Frames.clear();
			Elapsed = 0;
			if (SlowestAllowed >= Settings.Limit && ++Failed < Settings.Tries)
			{
				return;
			}
			Counts.push_back(Count);
			Fps.push_back(Reached);
			if (SlowestAllowed >= Settings.Limit)
			{
				bDone = true;
				return;
			}
			Failed = 0;
			Score = Count;
			Count = static_cast<int>(std::ceil(Count * Settings.Growth));
		}

	private:
		FStressSettings Settings;
		/// Milliseconds left in which the scene may still be loading.
		double Warmup;
		int Count;
		int Score = 0;
		int Failed = 0;
		bool bDone = false;
		double Elapsed = 0;
		std::vector<double> Frames;
		std::vector<int> Counts;
		std::vector<int> Fps;
	};
}
