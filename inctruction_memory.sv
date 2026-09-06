module instruction_memory
#( MEM_SIZE = 64 )
(
	input logic clk,
	input logic [31:0] im_addr_r,
	output logic [31:0] im_dataout,
	output logic im_ready
);

	logic [ 31 : 0 ] mem_unit [ MEM_SIZE-1 : 0 ];

	assign im_dataout = mem_unit[ im_addr_r >> 2 ];
	assign im_ready = im_addr_r[31:$clog2(MEM_SIZE)+2] == 'b0;

	initial $readmemb("C:/Users/Administrator/Documents/processor_3/init_memory.txt", mem_unit);

endmodule