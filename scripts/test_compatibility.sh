#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p /tmp/mc-fx-compat
${CXX:-c++} -std=c++20 -Wall -Wextra -Werror -fsanitize=address,undefined -Itests/host_stubs tests/compatibility.cpp -o /tmp/mc-fx-compat/test
ASAN_OPTIONS=detect_leaks=0 /tmp/mc-fx-compat/test
python3 - <<'PY'
import re,subprocess
from pathlib import Path
service=Path('mc_mitm/source/mc/mc_service.hpp').read_text()
methods={int(n):name for n,name in re.findall(r'AMS_SF_METHOD_INFO\(C, H,\s*(\d+), Result,\s*(\w+)',service)}
expected={6:'SetTriggerEffects',7:'ClearTriggerEffects',8:'GetAnalogTriggers',9:'SetLightbarColour',10:'ClearLightbarColour',11:'GetHapticsStatus',12:'PlayHaptics',13:'StopHaptics',14:'GetControllerInput'}
assert all(methods.get(k)==v for k,v in expected.items()),methods
source=Path('mc_mitm/source/controllers/dualsense_controller.cpp').read_text()
assert '<<<<<<<' not in source and '>>>>>>>' not in source
for report in ('0x01','0x31'):
 start=source.index('void DualsenseController::MapInputReport'+report)
 end=source.find('\n    void ',start+1)
 block=source[start:end]
 assert 'm_analog_left_trigger  = left_trigger.GetValue();' in block
 assert 'm_analog_right_trigger = right_trigger.GetValue();' in block
 assert 'right_trigger.GetNormalizedValue() > m_trigger_threshold' in block
 assert 'left_trigger.GetNormalizedValue()  > m_trigger_threshold' in block
paths=['exefs_patches','lib/Atmosphere-libs','lib/libnx','mc_mitm/source/bluetooth_mitm/btdrv_mitm_service.hpp','mc_mitm/source/controllers/switch_device_info.hpp','mc_mitm/source/controllers/switch_types.hpp']
for path in paths:
 result=subprocess.run(['git','diff','--cached','--exit-code','v0.16.1','--',path],capture_output=True)
 assert result.returncode==0,path
print('IPC commands 6-14 preserved; both input layouts reviewed; firmware-critical files match v0.16.1')
PY
