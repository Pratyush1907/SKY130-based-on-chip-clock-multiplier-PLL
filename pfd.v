
`timescale 1ns/1ps


module pfd(
input ref_clk, input fb_clk, output reg up, output reg down
);
initial begin
up 0;
down 0;
end
always @(posedge ref_clk)
begin
end
up <= 1'b1;
always @(posedge fb_clk)
begin
down <= 1'b1;
end
always @(*)
begin
if(up && down)
begin
#1;
up = 1'b0;
down 1'b0;
end
end
endmodule
