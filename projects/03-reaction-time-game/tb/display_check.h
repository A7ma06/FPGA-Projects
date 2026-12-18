#pragma once
// Reconstruct the OLED frames from rising SPI edges.
#include <array>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using Byte = uint8_t;
using Frame = array<Byte,512>;

static int cycle=0, edges=0, last_edge=0, last_dc=0;
static Byte value=0;
static vector<Byte> commands, pixels;
static void check(bool ok, const string &what) {
    if (!ok) throw runtime_error(what+" at clock "+to_string(cycle));
}
static void tick() {
    if (++cycle>350000000) throw runtime_error("Timeout");
    auto old=dut.oled_sclk;
    dut.clk=0; dut.eval(); dut.clk=1; dut.eval();
    if (old==dut.oled_sclk) return;
    check(cycle-last_edge>=5,"SCLK too fast");
    last_edge=cycle;
    if (!dut.oled_sclk) return;
    if (edges==0) last_dc=dut.oled_dc;
    check(last_dc==dut.oled_dc,"D/C changed within byte");
    value=Byte((value<<1)|dut.oled_sdin);
    if (++edges==8) {
        (last_dc ? pixels : commands).push_back(value);
        edges=0; value=0;
    }
}
static void advance(int n) {while (n-->0) tick();}
static Frame receive() {
    while(pixels.size()<512) tick();
    check(pixels.size()==512,"Frame length");
    Frame out{};
    copy(pixels.begin(),pixels.end(),out.begin());
    pixels.clear();
    advance(7);
    return out;
}
// Decode the doubled font back to ASCII using the transmitted pixels only.
static char identify(uint64_t x) {
    static const uint64_t codes[]={
        0x3e5149453e,0x00427f4000,0x4261514946,0x2141454b31,0x1814127f10,
        0x2745454539,0x3c4a494930,0x0171090503,0x3649494936,0x064949291e,
        0x7e0909097e,0x7f4141221c,0x7f49494941,0x3e4149497a,0x00417f4100,
        0x7f40404040,0x7f020c027f,0x3e4141413e,0x7f09192946,0x4649494931,
        0x01017f0101,0x3f4038403f,0x0304780403,0x00005f0000,0};
    for(int i=0;i<25;i++) if(codes[i]==x) return "0123456789ADEGILMORSTWY! "[i];
    return '?';
}
static string decode(const Frame &f) {
    string text;
    for(int x=0;x<128;x++) {
        check(!f[x] && !f[384+x],"Margins");
        if(x<5 || x>=125 || (x-5)%12>=10) check(!f[128+x] && !f[256+x],"Spacing");
    }
    for(int i=0;i<10;i++) {
        uint64_t glyph=0;
        for(int j=0;j<5;j++) {
            int x=5+12*i+2*j;
            check(f[128+x]==f[129+x] && f[256+x]==f[257+x],"Horizontal doubling");
            unsigned bits=f[128+x]+256*f[256+x], col=0;
            for(int y=0;y<8;y++) {
                auto pair=(bits>>(2*y))&3;
                check(pair==0 || pair==3,"Vertical doubling");
                if(pair) col |= 1u<<y;
            }
            glyph=(glyph<<8)|col;
        }
        text+=identify(glyph);
    }
    return text;
}
static void expect(const string &want) {
    string got=decode(receive());
    check(got==want,"Expected "+want+" got "+got);
    cout<<"PASS ["<<got<<"]\n";
}
