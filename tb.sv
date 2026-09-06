module tb();

	logic clk, rst;
	pipeline dut(.*);

	initial begin

		rst = 1;
		clk = 0;
		#5
		rst = 0;
		forever #5 clk = ~clk;

	end

endmodule