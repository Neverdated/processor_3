module immediate_gen
(
	input logic [32-1:0] instruction,
	output logic [ 32-1 : 0 ] immgen_out
);

	always_comb
		case(instruction[6:2])

			//S-TYPE
			5'b01000:
				immgen_out = {{(20){instruction[31]}}, instruction[31:25], instruction[11:7] };

			//B-TYPE
			5'b11000:
				immgen_out = {{(20){instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0 };

			//J-TYPE
			5'b11011:
				immgen_out = {{(12){instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0 };

			//U-TYPE
			5'b01101, 5'b00101:
				immgen_out = {instruction[31:12], 12'b0 };

			//I-TYPE
			5'b00000, 5'b11001, 5'b00100:
				immgen_out = {{(20){instruction[31]}}, instruction[31:20] };

			//R-TYPE does not have
			default:
				immgen_out = 'b0;

		endcase

endmodule