module hazard_manager
(
	input logic clk, rst,
	input logic writeback_ma, writeback_wb, load_ma, pc_set, im_ready,
	input logic [4:0] src_1_ex, src_2_ex, destination_ma, destination_wb,
	output logic [1:0] forward_ma, forward_wb,
	output logic stall_fi, reset_fi, stall_di, reset_di, reset_ex, reset_ma
);

	assign forward_ma[0] = writeback_ma & (src_1_ex == destination_ma);
	assign forward_ma[1] = writeback_ma & (src_2_ex == destination_ma);
	assign forward_wb[0] = writeback_wb & (src_1_ex == destination_wb);
	assign forward_wb[1] = writeback_wb & (src_2_ex == destination_wb);

	always_comb
	begin
		if(pc_set)
		begin
			reset_ma = 1;
			reset_ex = 1;
			stall_di = 1;
			reset_di = 1;
			stall_fi = 1;
			reset_fi = 1;
		end
		else if( ( ( src_1_ex == destination_ma ) | (  src_2_ex == destination_ma ) ) & load_ma )
		begin
			reset_ma = 0;
			reset_ex = 1;
			stall_di = 1;
			reset_di = 0;
			stall_fi = 1;
			reset_fi = ~im_ready;
		end
		else
		begin
			reset_ma = 0;
			reset_ex = 0;
			stall_di = 0;
			reset_di = 0;
			stall_fi = 0;
			reset_fi = ~im_ready;
		end
	end

endmodule