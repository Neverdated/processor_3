module memory_access
(
	input logic clk, rst,
	input logic carry, zero, overflow,
	input logic load_ma, store_ma, branch_ma, jump_ma, writeback_ma, reset_ma,
	input logic [2:0] branch_condition_ma,
	input logic [1:0] mem_opcode_ma,
	input logic [31:0] operand_2_ma, result_ma, pc_ma, dm_dataout,
	input logic [4:0] destination_ma,
	output logic dm_write, pc_set, writeback_wb,
	output logic [31:0] dm_addr_r, dm_addr_w,
	output logic [3:0] byte_enable,
	output logic [4:0] destination_wb,
	output logic [31:0] result_wb, dm_datain, pc_new
);

	logic [31:0] result;

	function void default_ma();
		pc_set <= 0;
		pc_new <= 'b0;
		writeback_wb <= 0;
		destination_wb <= 'b0;
		result_wb <= 'b0;
	endfunction

	always_ff @( posedge clk, posedge rst )
		if(rst)
		begin
			default_ma();
		end
		else if(reset_ma) default_ma();
		else begin
			pc_set <= 0;
			writeback_wb <= writeback_ma;
			destination_wb <= destination_ma;
			result_wb <= result;

			if(branch_ma)
			begin
				case(branch_condition_ma)

					//beq
					3'b000:
						if( zero )
						begin
							pc_new <= pc_ma;
							pc_set <= 1;
						end

					//bne
					3'b001:
						if( ~zero )
						begin
							pc_new <= pc_ma;
							pc_set <= 1;
						end

					//blt
					3'b100:
						if( result_ma[31] ^ overflow )
						begin
							pc_new <= pc_ma;
							pc_set <= 1;
						end

					//bge
					3'b101:
						if( result_ma[31] == overflow )
						begin
							pc_new <= pc_ma;
							pc_set <= 1;
						end

					//bltu
					3'b110:
						if( carry )
						begin
							pc_new <= pc_ma;
							pc_set <= 1;
						end

					//bgeu
					3'b111:
						if( ~carry )
						begin
							pc_new <= pc_ma;
							pc_set <= 1;
						end

					default:
						//interrupt
						$display("%t. ERROR: unknown funct3 in branch-instruction!", $time);

				endcase
			end

			if(jump_ma)
			begin
				pc_new <= pc_ma;
				pc_set <= 1;
			end
		end

	always_comb
		if(load_ma)
		begin
			case(mem_opcode_ma)

				2'b00:
					case(result_ma[1:0])

						2'b00: result = { {24{dm_dataout[7]}}, dm_dataout[7:0] };
						2'b01: result = { {24{dm_dataout[15]}}, dm_dataout[15:8] };
						2'b10: result = { {24{dm_dataout[23]}}, dm_dataout[23:16] };
						2'b11: result = { {24{dm_dataout[31]}}, dm_dataout[31:24] };

					endcase

				2'b01:
					case(result_ma[1:0])

						2'b00: result = { {16{dm_dataout[15]}}, dm_dataout[15:0] };
						2'b10: result = { {16{dm_dataout[31]}}, dm_dataout[31:16] };
						
						default:
						begin
							//interrupt
							$display("%t. ERROR: unknown opcode in load-instruction!", $time);
							result = { {16{dm_dataout[15]}}, dm_dataout[15:0] };
						end

					endcase

				2'b10:
					if( result_ma[0] | result_ma[1] )
					begin
						//interrupt
						$display("%t. ERROR: unknown opcode in load-instruction!", $time);
						result = dm_dataout;
					end
					else
						result = dm_dataout;

			endcase
		end
		else
			result = result_ma;

	always_comb
		if(store_ma)
		begin
			case(mem_opcode_ma)

				2'b00:
					case(result_ma[1:0])

						2'b00:
						begin
							byte_enable = 4'b0001;
							dm_datain = { 24'b0, operand_2_ma[7:0] };
						end

						2'b01:
						begin
							byte_enable = 4'b0010;
							dm_datain = { 16'b0, operand_2_ma[7:0], 8'b0 };
						end

						2'b10:
						begin
							byte_enable = 4'b0100;
							dm_datain = { 8'b0, operand_2_ma[7:0],  16'b0};
						end

						2'b11:
						begin
							byte_enable = 4'b1000;
							dm_datain = { operand_2_ma[7:0], 24'b0 };
						end

					endcase

				2'b01:
					case(result_ma[1:0])

						2'b00:
						begin
							byte_enable = 4'b0011;
							dm_datain = { 16'b0, operand_2_ma[15:0] };
						end

						2'b11:
						begin
							byte_enable = 4'b1100;
							dm_datain = { operand_2_ma[15:0], 16'b0 };
						end

						
						default:
						begin
							//interrupt
							$display("%t. ERROR: unknown funct3 in store-instruction!", $time);
							byte_enable = 4'b0011;
							dm_datain = { 16'b0, operand_2_ma[15:0] };
						end

					endcase

				2'b10:
					if( result_ma[1] | result_ma[0] )
					//trap
					begin
						byte_enable = 4'b1111;
						dm_datain = operand_2_ma;
					end
					else
					begin
						byte_enable = 4'b1111;
						dm_datain = operand_2_ma;
					end

				default:
				begin
					byte_enable = 4'b0000;
					dm_datain = 'b0;
				end

			endcase
		end
		else
			byte_enable = 4'b0000;

	assign dm_addr_r = result_ma;
	assign dm_addr_w = result_ma;
	assign dm_write = store_ma;

endmodule