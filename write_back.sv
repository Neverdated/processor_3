module write_back
(
	//input logic clk, rst,
	input logic writeback_wb,
	input logic [31:0] result_wb,
	input logic [4:0] destination_wb,
	output logic gpr_write,
	output logic [4:0] gpr_addr_w,
	output logic [31:0] gpr_datain
);

	// always_ff @( posedge clk, posedge rst )
	// 	if(rst)
	// 	begin
	// 		gpr_write <= 0;
	// 		gpr_addr_w <= 'b0;
	// 		gpr_datain <= 'b0;
	// 	end
	// 	else
	// 		if(writeback_wb)
	// 		begin
	// 			gpr_write <= 1;
	// 			gpr_addr_w <= destination_wb;
	// 			gpr_datain <= result_wb;
	// 		end
	// 		else
	// 			gpr_write <= 0;

	assign gpr_write = writeback_wb;
	assign gpr_addr_w = destination_wb;
	assign gpr_datain = result_wb;

endmodule