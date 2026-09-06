module data_memory
#( MEM_SIZE = 64 )
(
	input logic clk,
	input logic dm_write,
	input logic [31:0] dm_addr_r, dm_addr_w,
	input logic [31:0] dm_datain,
	input logic [3:0] byte_enable,
	output logic [31:0] dm_dataout
);

	logic [ 31 : 0 ] mem_unit [ MEM_SIZE-1 : 0 ];

	always_ff @( posedge clk )
		if(dm_write)
			for( integer i = 0; i < 4; i++ )
				if(byte_enable[i])
					mem_unit[ dm_addr_w >> 2 ][8*i+:8] <= dm_datain[8*i+:8];

	assign dm_dataout = mem_unit[ dm_addr_r >> 2 ];

endmodule