`timescale 1ns / 1ps
module lev_puls_conv(clk, rst_p, level_in, pulse_out);
input clk, rst_p, level_in;
output pulse_out;
localparam low=2'b00, pulse=2'b01, high=2'b10;
reg [1:0] cs, ns;

// CSL - Current state logic
always@(posedge clk or posedge rst_p)
begin
  if (rst_p)
    cs <= low;
  else
    cs <= ns;
end

// NSL - Next state logic
always@(*)
begin
  ns=cs;
  case(cs)
    low: if (level_in) ns=pulse;
    pulse:
    begin
      if (level_in) ns=high;
      else ns=low;
    end
    high: if (!level_in) ns=low;
    default: ns=low;
  endcase
end

// OPL - Only the pulse state asserts the output.
assign pulse_out=(cs==pulse);
endmodule
