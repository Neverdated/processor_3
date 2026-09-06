module pipeline
(

	input logic clk, rst

);

	//gpr interface
	logic gpr_write;
	logic [ 4 : 0 ] gpr_addr_r_1, gpr_addr_r_2, gpr_addr_w;
	logic [ 31 : 0 ] gpr_datain;
	logic [ 31 : 0 ] gpr_dataout_1, gpr_dataout_2;

	//pc interface
	logic pc_set;
	logic [31:0] pc_new;
	logic [31:0] pc;

	//data memory interface
	logic dm_write;
	logic [ 31 : 0 ] dm_addr_r, dm_addr_w;
	logic [31:0] dm_datain;
	logic [3:0] byte_enable;
	logic [31:0] dm_dataout;

	//instruction memory interface
	logic im_read;
	logic [ 31 : 0 ] im_addr_r;
	logic [ 31 : 0 ] im_dataout;
	logic im_ready;

	//fi -> di
	logic [31:0] instruction, pc_di;

	//di -> ex
	logic [2:0] funct3_ex;
	logic load_ex, store_ex, branch_ex, jump_ex, jump_type, writeback_ex, alu_src_ex;
	logic [3:0] alu_opcode_ex;
	logic [2:0] branch_condition_ex;
	logic [1:0] mem_opcode_ex;
	logic [31:0] operand_1, operand_2, immediate, pc_ex;
	logic [4:0] destination_ex;

	//ex -> ma
	logic [31:0] result_ma, pc_ma, operand_2_ma;
	logic [4:0] destination_ma;
	logic load_ma, store_ma, branch_ma, jump_ma, writeback_ma;
	logic [2:0] branch_condition_ma;
	logic [1:0] mem_opcode_ma;
	logic carry, zero, overflow;

	//ma -> wb
	logic writeback_wb;
	logic [4:0] destination_wb;
	logic [31:0] result_wb;

	//hazards
	logic [4:0] src_1_ex, src_2_ex;
	logic [1:0] forward_ma, forward_wb;
	logic stall_fi, reset_fi, stall_di, reset_di, reset_ex, reset_ma;

	register_file gpr(.*);
	program_counter pc_module(.*);
	data_memory dm(.*);
	instruction_memory im(.*);
	hazard_manager hu(.*);

	fetch_instruction fi(.*);
	decode_instruction di(.*);
	execute ex(.*);
	memory_access ma(.*);
	write_back wb(.*);

endmodule