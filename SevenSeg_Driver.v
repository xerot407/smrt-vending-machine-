`timescale 1ns / 1ps
module SevenSeg_Driver(clk_p, rst, tick_1kHz, show_change, credit, price, change, seg, an);
input clk_p, rst, tick_1kHz, show_change;
input [7:0] credit, price, change;
output [6:0] seg;
output [3:0] an;
reg [6:0] seg;
wire [3:0] digit;
wire [7:0] left_bcd, right_bcd;

// Binary to BCD for 0..99. Compare against tens, then subtract once.
function [7:0] bcd;
  input [7:0] value;
  reg [3:0] tens;
  reg [7:0] remainder;
  begin
    if (value >= 8'd90)
    begin
      tens = 4'd9;
      remainder = value - 8'd90;
    end
    else if (value >= 8'd80)
    begin
      tens = 4'd8;
      remainder = value - 8'd80;
    end
    else if (value >= 8'd70)
    begin
      tens = 4'd7;
      remainder = value - 8'd70;
    end
    else if (value >= 8'd60)
    begin
      tens = 4'd6;
      remainder = value - 8'd60;
    end
    else if (value >= 8'd50)
    begin
      tens = 4'd5;
      remainder = value - 8'd50;
    end
    else if (value >= 8'd40)
    begin
      tens = 4'd4;
      remainder = value - 8'd40;
    end
    else if (value >= 8'd30)
    begin
      tens = 4'd3;
      remainder = value - 8'd30;
    end
    else if (value >= 8'd20)
    begin
      tens = 4'd2;
      remainder = value - 8'd20;
    end
    else if (value >= 8'd10)
    begin
      tens = 4'd1;
      remainder = value - 8'd10;
    end
    else
    begin
      tens = 4'd0;
      remainder = value;
    end
    bcd = {tens, remainder[3:0]};
  end
endfunction
assign left_bcd = bcd(credit);
assign right_bcd = bcd(show_change ? change : price);

display_mux M0(clk_p, rst, tick_1kHz, left_bcd, right_bcd, digit, an);

// Active low, seg[6:0] = abcdefg
always @(*)
begin
  case (digit)
    0: seg = 7'b0000001;
    1: seg = 7'b1001111;
    2: seg = 7'b0010010;
    3: seg = 7'b0000110;
    4: seg = 7'b1001100;
    5: seg = 7'b0100100;
    6: seg = 7'b0100000;
    7: seg = 7'b0001111;
    8: seg = 7'b0000000;
    9: seg = 7'b0000100;
    default: seg = 7'b1111111;
  endcase
end
endmodule
