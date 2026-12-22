`timescale 1ns/1ps
module tb_SevenSeg_Driver;
    reg clk, rst, tick, mode;
    reg [7:0] credit, price, change;
    wire [6:0] seg;
    wire [3:0] an;
    integer i,j,m,d,expected,errors,checks;
    reg [6:0] decoded [0:9];
    SevenSeg_Driver dut(clk,rst,tick,mode,credit,price,change,seg,an);
    always #10 clk = ~clk;
    initial begin
        decoded[0]=7'h01; decoded[1]=7'h4f; decoded[2]=7'h12;
        decoded[3]=7'h06; decoded[4]=7'h4c; decoded[5]=7'h24;
        decoded[6]=7'h20; decoded[7]=7'h0f; decoded[8]=7'h00; decoded[9]=7'h04;
        clk=0; rst=1; tick=0; mode=0; credit=0; price=0; change=0;
        errors=0; checks=0;
        @(negedge clk);
        rst=0;
        for (m=0;m<2;m=m+1)
            for (i=0;i<100;i=i+1)
                for (j=0;j<100;j=j+1) begin
                    mode=m[0]; credit=i[7:0]; price=j[7:0]; change=8'd99-price;
                    for (d=0;d<4;d=d+1) begin
                        tick=0;
                        @(negedge clk);
                        expected=(d>=2)?i:((m==1)?99-j:j);
                        expected=(d%2==0)?expected%10:expected/10;
                        if (seg !== decoded[expected] || an !== ~(4'b0001<<d))
                            errors=errors+1;
                        checks=checks+1;
                        tick=1;
                        @(negedge clk);
                    end
                end
        $display("Digit checks = %0d, errors = %0d",checks,errors);
        #50 $stop;
    end
endmodule
