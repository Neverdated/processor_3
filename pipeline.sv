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

	register_file gpr
	(
		.clk(clk),
		.rst(rst),
		.gpr_write(gpr_write),
		.gpr_addr_r_1(gpr_addr_r_1),
		.gpr_addr_r_2(gpr_addr_r_2),
		.gpr_addr_w(gpr_addr_w),
		.gpr_datain(gpr_datain),
		.gpr_dataout_1(gpr_dataout_1),
		.gpr_dataout_2(gpr_dataout_2)
	);

	program_counter pc_module
	(
		.clk(clk),
		.rst(rst),
		.pc_set(pc_set),
		.stall_fi(stall_fi),
		.pc_new(pc_new),
		.pc(pc)
	);
	
	data_memory dm
	(
		.clk(clk),
		.dm_write(dm_write),
		.dm_addr_r(dm_addr_r),
		.dm_addr_w(dm_addr_w),
		.dm_datain(dm_datain),
		.byte_enable(byte_enable),
		.dm_dataout(dm_dataout)
	);

	instruction_memory im
	(
		.clk(clk),
		.im_addr_r(im_addr_r),
		.im_dataout(im_dataout),
		.im_ready(im_ready)
	);

	hazard_manager hu
	(
		.clk(clk),
		.rst(rst),
		.writeback_ma(writeback_ma),
		.writeback_wb(writeback_wb),
		.load_ma(load_ma),
		.pc_set(pc_set),
		.im_ready(im_ready),
		.src_1_ex(src_1_ex),
		.src_2_ex(src_2_ex),
		.destination_ma(destination_ma),
		.destination_wb(destination_wb),
		.forward_ma(forward_ma),
		.forward_wb(forward_wb),
		.stall_fi(stall_fi),
		.reset_fi(reset_fi),
		.stall_di(stall_di),
		.reset_di(reset_di),
		.reset_ex(reset_ex),
		.reset_ma(reset_ma)
	);



	fetch_instruction fi
	(
		.clk(clk),
		.rst(rst),
		.stall_fi(stall_fi),
		.reset_fi(reset_fi),
		.pc(pc),
		.im_dataout(im_dataout),
		.im_addr_r(im_addr_r),
		.instruction(instruction),
		.pc_di(pc_di)
	);

	decode_instruction di
	(
		.clk(clk),
		.rst(rst),
		.stall_di(stall_di),
		.reset_di(reset_di),
		.instruction(instruction),
		.pc_di(pc_di),
		.gpr_dataout_1(gpr_dataout_1),
		.gpr_dataout_2(gpr_dataout_2),
		.gpr_addr_r_1(gpr_addr_r_1),
		.gpr_addr_r_2(gpr_addr_r_2),
		.load_ex(load_ex),
		.store_ex(store_ex),
		.branch_ex(branch_ex),
		.jump_ex(jump_ex),
		.jump_type(jump_type),
		.writeback_ex(writeback_ex),
		.alu_src_ex(alu_src_ex),
		.alu_opcode_ex(alu_opcode_ex),
		.branch_condition_ex(branch_condition_ex),
		.mem_opcode_ex(mem_opcode_ex),
		.operand_1(operand_1),
		.operand_2(operand_2),
		.immediate(immediate),
		.pc_ex(pc_ex),
		.destination_ex(destination_ex),
		.src_1_ex(src_1_ex),
		.src_2_ex(src_2_ex)
	);

	execute ex
	(
		.clk(clk),
		.rst(rst),
		.load_ex(load_ex),
		.store_ex(store_ex),
		.branch_ex(branch_ex),
		.jump_ex(jump_ex),
		.jump_type(jump_type),
		.writeback_ex(writeback_ex),
		.alu_src_ex(alu_src_ex),
		.reset_ex(reset_ex),
		.alu_opcode_ex(alu_opcode_ex),
		.branch_condition_ex(branch_condition_ex),
		.mem_opcode_ex(mem_opcode_ex),
		.operand_1(operand_1),
		.operand_2(operand_2),
		.immediate(immediate),
		.pc_ex(pc_ex),
		.result_wb(result_wb),
		.destination_ex(destination_ex),
		.forward_ma(forward_ma),
		.forward_wb(forward_wb),
		.load_ma(load_ma),
		.store_ma(store_ma),
		.branch_ma(branch_ma),
		.jump_ma(jump_ma),
		.writeback_ma(writeback_ma),
		.branch_condition_ma(branch_condition_ma),
		.mem_opcode_ma(mem_opcode_ma),
		.result_ma(result_ma),
		.pc_ma(pc_ma),
		.operand_2_ma(operand_2_ma),
		.destination_ma(destination_ma),
		.carry(carry),
		.zero(zero),
		.overflow(overflow)
	);

	memory_access ma
	(
		.clk(clk),
		.rst(rst),
		.carry(carry),
		.zero(zero),
		.overflow(overflow),
		.load_ma(load_ma),
		.store_ma(store_ma),
		.branch_ma(branch_ma),
		.jump_ma(jump_ma),
		.writeback_ma(writeback_ma),
		.reset_ma(reset_ma),
		.branch_condition_ma(branch_condition_ma),
		.mem_opcode_ma(mem_opcode_ma),
		.operand_2_ma(operand_2_ma),
		.result_ma(result_ma),
		.pc_ma(pc_ma),
		.dm_dataout(dm_dataout),
		.destination_ma(destination_ma),
		.dm_write(dm_write),
		.pc_set(pc_set),
		.writeback_wb(writeback_wb),
		.dm_addr_r(dm_addr_r),
		.dm_addr_w(dm_addr_w),
		.byte_enable(byte_enable),
		.destination_wb(destination_wb),
		.result_wb(result_wb),
		.dm_datain(dm_datain),
		.pc_new(pc_new)
	);

	write_back wb
	(
		.writeback_wb(writeback_wb),
		.result_wb(result_wb),
		.destination_wb(destination_wb),
		.gpr_write(gpr_write),
		.gpr_addr_w(gpr_addr_w),
		.gpr_datain(gpr_datain)
	);

endmodule