
*timescale 1ns/1ps 


module tb_pfd;
reg ref_clk;
reg fb_clk;
wire up;
wire down;
pfd uut (
.ref_clk(ref_clk),
.fb_clk(fb_clk),
.up(up),
.down(down)
);
initial begin
ref_clk = 0;
fb_clk = 0;
end
// REF clock = 10ns period always #5 ref_clk = ~ref_clk;
// FB clock = 14ns period always #7 fb_clk = ~fb_clk;
initial begin
$dumpfile("pfd.vcd");
$dumpvars(0,tb_pfd);
#200;
$finish;
end

endmodule
