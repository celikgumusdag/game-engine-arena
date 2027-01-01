export ARENA_OUTPUT=/tmp/arena ARENA_MODE=stress
mkdir -p $ARENA_OUTPUT
bin=/tmp/out/Linux/GameEngineArena/Binaries/Linux/GameEngineArena-Linux-Shipping
chmod +x $bin
try() {
  name=$1; args=$2; shift 2
  rm -f $ARENA_OUTPUT/*
  for d in $HOME/.config/Epic/GameEngineArena/Saved/Config/Linux /tmp/out/Linux/GameEngineArena/Saved/Config/Linux; do
    mkdir -p $d; { echo '[SystemSettings]'; printf '%s\n' "$@"; } > $d/Engine.ini; done
  timeout 300 xvfb-run -a -s '-screen 0 1280x720x24' $bin GameEngineArena -AllowCPUDevices -sm5 -nosound -unattended -stdout $args > /tmp/log 2>&1
  echo "RESULT $name $(cat $ARENA_OUTPUT/stress.json 2>/dev/null || echo none)"
}
lumen="r.DynamicGlobalIlluminationMethod=0 r.ReflectionMethod=0 r.Lumen.DiffuseIndirect.Allow=0"
shadow="r.Shadow.Virtual.Enable=0 r.ShadowQuality=0 r.DistanceFieldAO=0 r.AmbientOcclusionLevels=0 r.SSR.Quality=0 r.Nanite=0"
rest="r.SeparateTranslucency=0 r.VolumetricFog=0 r.SkyAtmosphere=0 r.VolumetricCloud=0 r.DepthOfFieldQuality=0 r.BloomQuality=0 r.LocalExposure=0 r.EyeAdaptationQuality=0"
try base ""
find $HOME/.config/Epic -maxdepth 6 | head -20
try lumen "" $lumen
try shadow "" $lumen $shadow
try rest "" $lumen $shadow $rest
try half "" r.ScreenPercentage=50
try halfrest "" $lumen $shadow $rest r.ScreenPercentage=50
try small "-windowed -ResX=320 -ResY=180" $lumen $shadow $rest
try scal0 "" sg.PostProcessQuality=0 sg.ShadowQuality=0 sg.GlobalIlluminationQuality=0 sg.ReflectionQuality=0 sg.EffectsQuality=0 sg.ShadingQuality=0 sg.AntiAliasingQuality=0
exit 0
