module program_counter
(
	input logic clk, rst,
	input logic pc_set, stall_fi,
	input logic [31:0] pc_new,
	output logic [31:0] pc
);

	logic [31:0] pc_reg;

	always_ff @( posedge clk, posedge rst )
		if(rst)
			pc_reg <= 'b0;
		else
			pc_reg <= pc_set ? pc_new : (stall_fi ? pc_reg : pc_reg + 'd4);

	assign pc = pc_reg;

endmodule