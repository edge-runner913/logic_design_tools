module LED_temper (
	input [3:0] number,
	input from1,
	output reg [15:0] led
);
	integer i;
    always @(*) begin
        for (i = 0; i < 16; i = i + 1) begin
            if (i < number + from1)
                led[i] = 1'b1; // bits less than number are set to 1
            else
                led[i] = 1'b0;
        end
    end
endmodule
