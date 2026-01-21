module tb_freecell();
	
	//Source & Dest refer to the columns from which a card will be taken and placed, respectively
	//Win switches from 0 to 1 when all cards are successfully placed in their home cells.
	reg clock;
	reg [3:0] source, dest;
	wire win;
	integer i, j;
	
	//connect to FCPlayer. CHECK NAMES AGAINST MODULE.
	freecellPlayer UUT(
	.clock (clock),
	.source (source),
	.dest (dest),
	.win (win)
	);
	
	initial begin
		clock = 0;
		forever #5 clock = ~clock;
	end
	
	// Task for applying a move
    	task apply_move;
        	input [3:0] src;
        	input [3:0] dst;
        	begin
            		source = src;
            		dest = dst;
			#10;
        	end
    	endtask
	
	initial begin
		//Provide a move (source-destination pair), and wait #5 before the next one.
		source = 4'b0000;
		dest = 4'b0000;
		// Apply moves using the apply_move task
        	apply_move(4'b0000, 4'b1111);
        	apply_move(4'b0000, 4'b1111);
        	apply_move(4'b0001, 4'b1111);
        	apply_move(4'b0010, 4'b1111);
        	apply_move(4'b0101, 4'b1000);  // 5 moves have elapsed
        	apply_move(4'b0101, 4'b1111);
        	apply_move(4'b0010, 4'b1001);
        	apply_move(4'b0010, 4'b1111);
        	apply_move(4'b0101, 4'b1010);
        	apply_move(4'b0101, 4'b1111);  // 10 moves have elapsed
        	apply_move(4'b1010, 4'b0110);
        	apply_move(4'b0001, 4'b1010);
        	apply_move(4'b0001, 4'b1011);
        	apply_move(4'b0001, 4'b1111);
        	apply_move(4'b0001, 4'b0100);  // 15 moves
        	apply_move(4'b0011, 4'b0110);
        	apply_move(4'b0011, 4'b0001);
        	apply_move(4'b0011, 4'b0111);
        	apply_move(4'b1011, 4'b0111);
        	apply_move(4'b0011, 4'b1111);  // 20 moves
        	apply_move(4'b0011, 4'b0101);
        	apply_move(4'b0010, 4'b1111);
        	apply_move(4'b0011, 4'b1111);
        	apply_move(4'b1000, 4'b1111);
        	apply_move(4'b0011, 4'b1111);  // 25 moves
        	apply_move(4'b0000, 4'b1111);
        	apply_move(4'b0000, 4'b1000);
        	apply_move(4'b0000, 4'b1011);
        	apply_move(4'b0000, 4'b0011);
        	apply_move(4'b0000, 4'b1111);  // 30 moves
        	apply_move(4'b0010, 4'b0000);
        	apply_move(4'b0010, 4'b1111);
        	apply_move(4'b1011, 4'b0010);
        	apply_move(4'b0001, 4'b1011);
        	apply_move(4'b0001, 4'b0011);  // 35 moves
        	apply_move(4'b1011, 4'b0011);
        	apply_move(4'b0001, 4'b1111);
        	apply_move(4'b0100, 4'b1011);
        	apply_move(4'b0100, 4'b0001);
        	apply_move(4'b0100, 4'b1111);  // 40 moves
        	apply_move(4'b0100, 4'b1111);
        	apply_move(4'b1011, 4'b0000);
        	apply_move(4'b0111, 4'b1011);
        	apply_move(4'b0111, 4'b1111);
        	apply_move(4'b0110, 4'b1111);  // 45 moves
        	apply_move(4'b0001, 4'b1111);
        	apply_move(4'b0011, 4'b0001);
        	apply_move(4'b0011, 4'b1111);
        	apply_move(4'b0011, 4'b0101);
        	apply_move(4'b0010, 4'b0011);  // 50 moves
        	apply_move(4'b0010, 4'b1111);
        	apply_move(4'b0100, 4'b1111);
        	apply_move(4'b1001, 4'b1111);
        	apply_move(4'b0110, 4'b1001);
        	apply_move(4'b0110, 4'b0101);  // 55 moves
        	apply_move(4'b1001, 4'b0101);
       		apply_move(4'b0000, 4'b0010);
        	apply_move(4'b0000, 4'b0011);
        	apply_move(4'b0010, 4'b0011);
        	apply_move(4'b0110, 4'b1001);  // 60 moves
        	apply_move(4'b0110, 4'b0000);
        	apply_move(4'b0110, 4'b0010);
        	apply_move(4'b0110, 4'b1111);
        	apply_move(4'b0110, 4'b1111);
        	apply_move(4'b1011, 4'b1111);  // 65 moves
        	apply_move(4'b0111, 4'b1011);
        	apply_move(4'b0111, 4'b1111);
        	apply_move(4'b0011, 4'b1111);
        	apply_move(4'b0001, 4'b1111);
        	apply_move(4'b0111, 4'b1111);  // 70 moves
        	apply_move(4'b0011, 4'b1111);
        	apply_move(4'b0111, 4'b1111);
        	apply_move(4'b0111, 4'b1111);
        	apply_move(4'b0100, 4'b1111);
        	apply_move(4'b0010, 4'b1111);  // 75 moves
		apply_move(4'b1010, 4'b1111);
        	apply_move(4'b0101, 4'b0110);
        	apply_move(4'b0101, 4'b1111);
        	apply_move(4'b0111, 4'b1111);
        	apply_move(4'b0101, 4'b0111);  // 80 moves
        	apply_move(4'b0101, 4'b1111);
        	apply_move(4'b1001, 4'b1111);
        	apply_move(4'b0101, 4'b0001);
        	apply_move(4'b0101, 4'b1111);
        	apply_move(4'b1000, 4'b1111);  // 85 moves
        	apply_move(4'b0000, 4'b1111);
        	apply_move(4'b1011, 4'b1111);
        	apply_move(4'b0110, 4'b1111);
        	apply_move(4'b0011, 4'b1111);
        	apply_move(4'b0111, 4'b1111);  // 90 moves
        	apply_move(4'b0100, 4'b1111);
        	apply_move(4'b0001, 4'b1111);  // Game won after 92 moves
        	#100;
        	$finish;
		
	end

	always @(posedge clock) begin
    		// Display the current state of the freecells and homecells
    		$display("Current game state after move at time %0t:", $time);
    
    		// Display free cells
    		$display("Free Cells:");
    		for (i = 0; i < 4; i = i + 1) begin
        		$display("freecells[%0d]: %b", i, UUT.freecells[i]);
    		end

    		// Display home cells
    		$display("Home Cells:");
    		for (i = 0; i < 4; i = i + 1) begin
        		$write("homecells[%0d]: ", i);
        		for (j = 0; j < 13; j = j + 1) begin
            			$write("%b ", UUT.homecells[i][j]);
        		end
        		$write("\n");
    		end

		// Display columns of the tableau
		$display("Piles:");
		for (i = 0; i < 8; i = i + 1) begin
        		$write("piles[%0d]: ", i);
        		for (j = 0; j < 19; j = j + 1) begin
            			$write("%b ", UUT.piles[i][j]);
        		end
        		$write("\n");
    		end

		// Display card being moved
		$display("card:");
		$display("%b ", UUT.card);

		// Display cardSpot
		$display("cardPlaced:");
		$display("%b ", UUT.cardPlaced);

    		// Display win condition
    		$display("Win status: %b", win);
    		$display("---------------------------------------------------------");
	end
	
endmodule