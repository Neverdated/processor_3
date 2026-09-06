module fetch_instruction
(
	input logic clk, rst,
	input logic stall_fi, reset_fi,
	input logic [31:0] pc, im_dataout,
	output logic [31:0] im_addr_r,
	output logic [31:0] instruction, pc_di
);

	function void default_fi();
		instruction <= 'b0010011;
		pc_di <= 'b0;
	endfunction

	always_ff @( posedge clk, posedge rst )
		if(rst)
		begin
			default_fi();
		end
		else if(reset_fi) default_fi();
		else if(~stall_fi)
			begin
				instruction <= im_dataout;
				pc_di <= pc;
			end

	assign im_addr_r = pc;


endmodule