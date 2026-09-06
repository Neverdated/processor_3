package instruction_type;

	typedef enum logic[4:0]
	{

		LOAD = 5'b00001,
		STORE = 5'b00010,
		BRANCH = 5'b00100,
		JUMP = 5'b01000,
		ALU = 5'b10000

	} instructionType_e;
	
endpackage : instruction_type