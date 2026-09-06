module register_file
(
	input logic clk, rst,
	input logic gpr_write,
	input logic [ 4 : 0 ] gpr_addr_r_1, gpr_addr_r_2, gpr_addr_w,
	input logic [ 31 : 0 ] gpr_datain,
	output logic [ 31 : 0 ] gpr_dataout_1, gpr_dataout_2
);

	logic [ 31 : 0 ] mem_unit [ 31 : 0 ];

	always_ff @( posedge clk, posedge rst )
		if(rst)
		begin
			for( integer i = 0; i < 32; i++ )
				mem_unit[i] <= 'b0;
		end
		else
		begin
			if(gpr_write)
				mem_unit[gpr_addr_w] <= gpr_datain;
			mem_unit[0] <= 'b0;
		end

	assign gpr_dataout_1 = ( gpr_write && gpr_addr_w == gpr_addr_r_1 && gpr_addr_r_1 != 'b0 ) ? gpr_datain : mem_unit[gpr_addr_r_1];
	assign gpr_dataout_2 = ( gpr_write && gpr_addr_w == gpr_addr_r_2 && gpr_addr_r_2 != 'b0 ) ? gpr_datain :  mem_unit[gpr_addr_r_2];

endmodule