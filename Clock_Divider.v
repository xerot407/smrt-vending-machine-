`timescale 1ns / 1ps
module Clock_Divider(clk_p, rst, timer_en, tick_1Hz, tick_1kHz);
input clk_p, rst, timer_en;
output tick_1Hz, tick_1kHz;
parameter [25:0] SECOND = 26'd50000000;
parameter [15:0] SCAN = 16'd50000;

timer_1s #(.SECOND(SECOND)) seconds(clk_p, rst, timer_en, tick_1Hz);
timer_1ms #(.SCAN(SCAN)) refresh(clk_p, rst, tick_1kHz);
endmodule
