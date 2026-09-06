module execute
(
	input logic clk, rst,
	input logic load_ex, store_ex, branch_ex, jump_ex, jump_type, writeback_ex, alu_src_ex, reset_ex,
	input logic [3:0] alu_opcode_ex,
	input logic [2:0] branch_condition_ex,
	input logic [1:0] mem_opcode_ex,
	input logic [31:0] operand_1, operand_2, immediate, pc_ex, result_wb,
	input logic [4:0] destination_ex,
	input logic [1:0] forward_ma, forward_wb,
	output logic load_ma, store_ma, branch_ma, jump_ma, writeback_ma,
	output logic [2:0] branch_condition_ma,
	output logic [1:0] mem_opcode_ma,
	output logic [31:0] result_ma, pc_ma, operand_2_ma,
	output logic [4:0] destination_ma,
	output logic carry, zero, overflow
);

	logic signed [31:0] operand_a;
	logic [31:0] sum, pc_sum, pc_operand, operand_b, result, operand_1_bp, operand_2_bp;
	logic carry_wire, overflow_wire;

	function void default_ma();
		result_ma <= 'b0;
		destination_ma <= 'b0;
		operand_2_ma <= 'b0;
		pc_ma <= 'b0;
		branch_condition_ma <= 3'b000;
		mem_opcode_ma <= 2'b00;
		load_ma <= 0;
		store_ma <= 0;
		branch_ma <= 0;
		jump_ma <= 0;
		writeback_ma <= 0;
		zero <= 1;
		carry <= 0;
		overflow <= 0;
	endfunction
	

	always_ff @( posedge clk, posedge rst )
		if(rst)
		begin
			default_ma();
		end
		else if(reset_ex) default_ma();
		else
		begin
			result_ma <= result;
			pc_ma <= pc_sum;
			destination_ma <= destination_ex;
			load_ma <= load_ex;
			store_ma <= store_ex;
			branch_ma <= branch_ex;
			jump_ma <= jump_ex;
			writeback_ma <= writeback_ex;
			branch_condition_ma <= branch_condition_ex;
			mem_opcode_ma <= mem_opcode_ex;
			operand_2_ma <= operand_2_bp;
			zero <= result == 'b0;
			carry <= carry_wire;
			overflow <= overflow_wire;
		end

	always_comb
		case(alu_opcode_ex[2:0])

			//add, sub
			3'b000:
			begin
				operand_b = jump_ex ? 'd4 : alu_src_ex ? (alu_opcode_ex[3] ? ~operand_2_bp : operand_2_bp) : immediate;
				result = sum;
			end

			//sll
			3'b001:
			begin
				operand_b = alu_src_ex ? operand_2_bp : immediate;
				result = operand_a << operand_b[4:0];
			end

			//slt
			3'b010:
			begin
				operand_b = alu_src_ex ? ~operand_2_bp : ~immediate;
				result = sum[31] ^ overflow_wire;
			end

			//sltu
			3'b011:
			begin
				operand_b = alu_src_ex ? ~operand_2_bp : ~immediate;
				result = ~carry;
			end

			//xor
			3'b100:
			begin
				operand_b = alu_src_ex ? operand_2_bp : immediate;
				result = operand_a ^ operand_b;
			end

			//sra, srl
			3'b101:
			begin
				operand_b = alu_src_ex ? operand_2_bp : immediate;
				result = alu_opcode_ex[3] ? operand_a >>> operand_b[4:0] : operand_a >> operand_b[4:0];
			end

			//or
			3'b110:
			begin
				operand_b = alu_src_ex ? operand_2_bp : immediate;
				result = operand_a | operand_b;
			end

			//and
			3'b111:
			begin
				operand_b = alu_src_ex ? operand_2_bp : immediate;
				result = alu_opcode_ex[3] ? immediate : operand_a & operand_b;
			end

		endcase

	always_comb
		case({operand_a[31],operand_b[31],sum[31]})
			3'b001, 3'b110:
				overflow_wire = 1;
			default:
				overflow_wire = 0;
		endcase

	assign operand_a = jump_ex ? pc_ex : operand_1_bp;
	assign {carry_wire, sum} = alu_opcode_ex[3] & alu_src_ex ? operand_a + operand_b + 1 : operand_a + operand_b;
	assign pc_operand = jump_type ? pc_ex : operand_1_bp;
	assign pc_sum = pc_operand + immediate;
	assign operand_1_bp = forward_ma[0] ? result_ma : ( forward_wb[0] ? result_wb : operand_1 );
	assign operand_2_bp = forward_ma[1] ? result_ma : ( forward_wb[1] ? result_wb : operand_2 );

endmodule