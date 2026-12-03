#include <cassert>
#include <cmath>
#include <cstddef>
#include <cstdio>
#include "../mc_mitm/source/controllers/switch_analog_trigger.hpp"
#include "../mc_mitm/source/controllers/trigger_effects.hpp"
using namespace ams::controller;
static_assert(sizeof(AnalogTriggerType<u8>)==1);
static_assert(sizeof(AnalogTriggerState)==4);
static_assert(sizeof(ControllerInput)==8);
static_assert(sizeof(HapticsStatus)==76);
static_assert(sizeof(TriggerEffects)==22);
static_assert(offsetof(TriggerEffects,right)==0 && offsetof(TriggerEffects,left)==11);
static_assert(sizeof(HapticVoice)==16 && sizeof(HapticVoices)==68);
int main() {
    unsigned checks=0;
    float previous=-1;
    for(unsigned raw=0;raw<=255;++raw) {
        AnalogTrigger trigger(AnalogTriggerType<u8>{static_cast<u8>(raw)});
        assert(trigger.GetValue()==raw); ++checks;
        const float value=trigger.GetNormalizedValue();
        assert(value>=0 && value<=1 && value>=previous); ++checks;
        previous=value;
        for(float threshold: {0.0f,0.1f,0.25f,0.5f,0.75f,0.9f,1.0f}) {
            assert((value>threshold)==(raw>threshold*255.0f)); ++checks;
        }
    }
    TriggerEffects effects{};
    effects.right.mode=0x25; effects.right.params[0]=0xAB;
    effects.left.mode=0x21; effects.left.params[0]=0xCD;
    const auto* bytes=reinterpret_cast<const u8*>(&effects);
    assert(bytes[0]==0x25 && bytes[1]==0xAB && bytes[11]==0x21 && bytes[12]==0xCD);
    std::printf("%u analog checks passed; FX ABI sizes and right/left byte order preserved\n",checks);
}
