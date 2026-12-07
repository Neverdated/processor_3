module decode_instruction
(
	input logic clk, rst,
	input logic stall_di, reset_di,
	input logic [31:0] instruction, pc_di, gpr_dataout_1, gpr_dataout_2,
	output logic [4:0] gpr_addr_r_1, gpr_addr_r_2,
	output logic load_ex, store_ex, branch_ex, jump_ex, jump_type, writeback_ex, alu_src_ex,
	output logic [3:0] alu_opcode_ex,
	output logic [2:0] branch_condition_ex,
	output logic [1:0] mem_opcode_ex,
	output logic [31:0] operand_1, operand_2, immediate, pc_ex,
	output logic [4:0] destination_ex, src_1_ex, src_2_ex
);

	logic [ 31 : 0 ] immgen_out;

	immediate_gen immgen (.*);

	function void default_di();
		destination_ex <= 'b0;
		pc_ex <= 'b0;
		src_1_ex <= 'b0;
		src_2_ex <= 'b0;
		branch_condition_ex <= 3'b000;
		mem_opcode_ex <= 2'b00;
		load_ex <= 0;
		store_ex <= 0;
		branch_ex <= 0;
		jump_ex <= 0;
		jump_type <= 0;
		alu_src_ex <= 0;
		writeback_ex <= 0;
		alu_opcode_ex <= 4'b0000;
		operand_1 <= 'b0;
		operand_2 <= 'b0;
		immediate <= 'b0;
	endfunction

	always_ff @( posedge clk, posedge rst )
		if(rst)
		begin
			default_di();
		end
		else
			if(reset_di) default_di();
			else if(~stall_di)
			begin
				destination_ex <= instruction[11:7];
				pc_ex <= pc_di;
				src_1_ex <= instruction[19:15];
				src_2_ex <= instruction[24:20];
				branch_condition_ex <= instruction[14:12];
				mem_opcode_ex <= instruction[13:12];
				operand_1 <= gpr_dataout_1;
				operand_2 <= gpr_dataout_2;
				immediate <= immgen_out;

				unique casez(instruction[6:0])

					//load
					7'b0000011:
					begin
						load_ex <= 1;
						store_ex <= 0;
						branch_ex <= 0;
						jump_ex <= 0;
						jump_type <= 0;
						writeback_ex <= 1;
						alu_src_ex <= 0;
						alu_opcode_ex <= 4'b0000;
					end
					
					//store
					7'b0100011:
					begin
						load_ex <= 0;
						store_ex <= 1;
						branch_ex <= 0;
						jump_ex <= 0;
						jump_type <= 0;
						writeback_ex <= 0;
						alu_src_ex <= 0;
						alu_opcode_ex <= 4'b0000;
					end

					//branch
					7'b1100011:
					begin
						load_ex <= 0;
						store_ex <= 0;
						branch_ex <= 1;
						jump_ex <= 0;
						jump_type <= 1;
						writeback_ex <= 0;
						alu_src_ex <= 1;
						alu_opcode_ex <= 4'b1000;
					end

					//jal, auipc
					7'b1101111, 7'b0010111:
					begin
						load_ex <= 0;
						store_ex <= 0;
						branch_ex <= 0;
						jump_ex <= 1;
						jump_type <= 1;
						writeback_ex <= 1;
						alu_src_ex <= 0;
						alu_opcode_ex <= 4'b0000;
					end

					//jalr
					7'b1100111:
					begin
						load_ex <= 0;
						store_ex <= 0;
						branch_ex <= 0;
						jump_ex <= 1;
						jump_type <= 0;
						writeback_ex <= 1;
						alu_src_ex <= 0;
						alu_opcode_ex <= 4'b0000;
					end

					//alu
					7'b0?10011:
					begin
						load_ex <= 0;
						store_ex <= 0;
						branch_ex <= 0;
						jump_ex <= 0;
						jump_type <= 0;
						writeback_ex <= 1;
						alu_src_ex <= instruction[5];
						alu_opcode_ex <= { instruction[30], instruction[14:12] };
					end

					//lui
					7'b0110111:
					begin
						load_ex <= 0;
						store_ex <= 0;
						branch_ex <= 0;
						jump_ex <= 0;
						jump_type <= 0;
						writeback_ex <= 1;
						alu_src_ex <= 0;
						alu_opcode_ex <= 4'b1111;
					end

					//interrupt
					default:
						$display("%t. ERROR: unknown instruction opcode!", $time);

				endcase
			end

	assign gpr_addr_r_1 = instruction[19:15];
	assign gpr_addr_r_2 = instruction[24:20];

endmodule