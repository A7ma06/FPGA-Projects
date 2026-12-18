#include "Voled_controller.h"
static Voled_controller dut;
#include "display_check.h"

int main() {
    dut.rst=1; dut.game_state=0; dut.reaction_time=0;
    advance(4);
    check(dut.oled_vdd && dut.oled_vbat && dut.oled_res,"Cold reset");
    dut.rst=0;
    while(dut.oled_vdd) tick();
    int t=cycle;
    while(dut.oled_res) tick();
    check(cycle-t==100000,"VDD delay");
    t=cycle;
    while(!dut.oled_res) tick();
    check(cycle-t==1000,"Reset pulse");
    while(dut.oled_vbat) tick();
    const vector<Byte> init={0xae,0xd5,0x80,0xa8,31,0xd3,0,0x40,0x8d,0x14,
        0xd9,0xf1,0x81,0x0f,0xa0,0xc0,0xda,0,0x20,0,0x21,0,127,0x22,0,3};
    check(commands==init && pixels.empty(),"Configuration");
    advance(10000000);
    check(commands==init && pixels.empty() && !dut.oled_sclk,"VBAT delay");
    check(receive()==Frame{},"RAM clear");
    while(commands.size()==init.size()) tick();
    check(commands.back()==0xaf && !dut.ready,"Display on");
    cout<<"PASS startup, 26 configuration bytes, 512 zero bytes, display on\n";
    expect("  READY   ");
    check(dut.ready,"ready flag");
    dut.game_state=1; expect("   WAIT   ");
    dut.game_state=2; expect("    GO    ");
    for(int n=0;n<1500;n++){dut.reaction_time=n;tick();}
    check(pixels.empty() && !dut.oled_sclk,"Redraw during GO");
    dut.game_state=4; dut.reaction_time=237;
    while(pixels.size()<180) tick();
    dut.game_state=3; dut.reaction_time=0; // update during first result
    expect("  237 MS  ");
    expect("TOO EARLY!");
    dut.game_state=4;
    for(int n:{0,1,6,9,10,99,100,177,999,1000,3271,4095}) {
        dut.reaction_time=n;
        string digit=to_string(n);
        expect(string(5-digit.size(),' ')+digit+" MS  ");
    }
    advance(10000);
    check(pixels.empty() && commands.size()==27 && dut.ready,"Unexpected traffic");
    cout<<"PASS no redundant redraw or extra commands\n";
    dut.final();
}
