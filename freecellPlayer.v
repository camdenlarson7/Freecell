module freecellPlayer(clock, source, dest, win);

	input clock;
	input[3:0] source, dest;
	output reg win;
	reg [5:0] piles [0:7] [0:18];		// columns of the tableau
	reg [5:0] freecells [0:3];		// free cells
	reg [5:0] homecells [0:3] [0:12];	// home cells
	reg gameWon;
	reg cardFound;
	reg cardPlaced;

	integer i, j;
	integer x;

	// Declare suits
	localparam S = 2'b10;  // Spades
	localparam H = 2'b00;  // Hearts
	localparam C = 2'b11;  // Clubs
	localparam D = 2'b01;  // Diamonds

	// Declare card values (Ace to King)
	localparam A  = 4'b0001;  // Ace
	localparam v2  = 4'b0010;  // 2
	localparam v3  = 4'b0011;  // 3
	localparam v4  = 4'b0100;  // 4
	localparam v5  = 4'b0101;  // 5
	localparam v6  = 4'b0110;  // 6
	localparam v7  = 4'b0111;  // 7
	localparam v8  = 4'b1000;  // 8
	localparam v9  = 4'b1001;  // 9
	localparam v10 = 4'b1010;  // 10
	localparam J  = 4'b1011;  // Jack
	localparam Q  = 4'b1100;  // Queen
	localparam K  = 4'b1101;  // King

	// Adjust pile_data to be packed
	reg [41:0] pile_data [0:7];  // Each pile entry stores 7 cards (6 bits each = 42 bits)

	// Declare card-related variables as reg
	reg [5:0] card;
	reg [1:0] dest_suit;
	reg [3:0] dest_value;
	reg [1:0] card_suit;
	reg [3:0] card_value;

	initial begin
    		// Adjustable game setup
    		pile_data[0] = {S, v4, D, J, D, v10, D, v6, S, v3, D, A, H, A};  // Pile 1
    		pile_data[1] = {S, v5, S, v10, H, v8, C, v4, H, v6, H, K, H, v2};  // Pile 2
    		pile_data[2] = {S, J, C, v7, C, v9, C, v6, C, v2, S, K, C, A};   // Pile 3
    		pile_data[3] = {H, v4, S, A, C, Q, C, v5, S, v7, H, v9, S, v8};  // Pile 4
    		pile_data[4] = {D, Q, H, J, S, Q, S, v6, D, v2, S, v9, 6'b000000}; // Pile 5
    		pile_data[5] = {D, v5, D, K, C, v3, D, v9, H, v3, S, v2, 6'b000000}; // Pile 6
    		pile_data[6] = {H, v5, D, v3, H, Q, D, v7, C, K, C, v10, 6'b000000}; // Pile 7
    		pile_data[7] = {C, J, D, v4, H, v10, C, v8, H, v7, D, v8, 6'b000000}; // Pile 8
		// Assign cards to piles manually
		for (i = 0; i < 8; i = i + 1) begin
    			// Assign each card to piles[i][n] manually
    			piles[i][0] = {pile_data[i][41], pile_data[i][40], pile_data[i][39], pile_data[i][38], pile_data[i][37], pile_data[i][36]};  // First card
    			piles[i][1] = {pile_data[i][35], pile_data[i][34], pile_data[i][33], pile_data[i][32], pile_data[i][31], pile_data[i][30]};  // Second card
    			piles[i][2] = {pile_data[i][29], pile_data[i][28], pile_data[i][27], pile_data[i][26], pile_data[i][25], pile_data[i][24]};  // Third card
    			piles[i][3] = {pile_data[i][23], pile_data[i][22], pile_data[i][21], pile_data[i][20], pile_data[i][19], pile_data[i][18]};  // Fourth card
    			piles[i][4] = {pile_data[i][17], pile_data[i][16], pile_data[i][15], pile_data[i][14], pile_data[i][13], pile_data[i][12]};  // Fifth card
    			piles[i][5] = {pile_data[i][11], pile_data[i][10], pile_data[i][9], pile_data[i][8], pile_data[i][7], pile_data[i][6]};      // Sixth card
    			piles[i][6] = {pile_data[i][5], pile_data[i][4], pile_data[i][3], pile_data[i][2], pile_data[i][1], pile_data[i][0]};        // Seventh card

    			// Set the remaining pile slots to 6'b000000
    			for (j = 7; j < 19; j = j + 1) begin
        			piles[i][j] = 6'b000000;
    			end
		end
		win <= 0;
		gameWon <= 0;
		cardFound <= 0;
		cardPlaced <= 0;
		// Initialize all free cells to 6'b000000
    		for (i = 0; i < 4; i = i + 1) begin
        		freecells[i] = 6'b000000;
    		end
    
    		// Initialize all home cells to 6'b000000
    		for (i = 0; i < 4; i = i + 1) begin
        		for (j = 0; j < 13; j = j + 1) begin
            			homecells[i][j] = 6'b000000;
        		end
    		end
	end

	// always block to handle moves
	always @ (posedge clock) begin
		cardFound = 0;
		cardPlaced = 0;
		// if the source is a free cell
		if (source[3:2] == 2'b10) begin
			if (freecells[source[1:0]] != 6'b000000 ) begin // checks that there is a card in the free cell
				card = freecells[source[1:0]]; // sets the temporary card to the card in the free cell
				card_suit = card[5:4];
            			card_value = card[3:0];
				// if the destination is a free cell
				if (dest[3:2] == 2'b10) begin 
					if (freecells[dest[1:0]] == 6'b000000) begin
						freecells[dest[1:0]] <= card;
						freecells[source[1:0]] <= 6'b000000;
					end

				// if the destination is a column of the tableau
				end else if (dest[3] == 1'b0) begin
					for (x = 18; x >= 0; x = x-1) begin
						if (piles[dest[2:0]][x] != 6'b000000) begin
							dest_suit = piles[dest[2:0]][x][5:4];
							dest_value = piles[dest[2:0]][x][3:0];
							 if ((dest_suit[1] != card_suit[1]) && (dest_value == card_value + 1)) begin
                						// Place the card on the next empty slot
                						piles[dest[2:0]][x+1] <= card;
                						freecells[source[1:0]] <= 6'b000000;  // Empty the source free cell
            						end
						 end else if (x == 0) begin
            						// If the pile is empty, place the card in the first slot
            						piles[dest[2:0]][x] <= card;
            						freecells[source[1:0]] <= 6'b000000;
        					end
					end

				// if the destination is a home cell
				end else if (dest[3:2] == 2'b11) begin
					
					case (card_suit)
						2'b00: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[0][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[0][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[0][x + 1] <= card;
                        						freecells[source[1:0]] <= 6'b000000;  // Empty the source free cell
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == 4'b0001) begin
                        						homecells[0][x] <= card;
                        						freecells[source[1:0]] <= 6'b000000;
                    						end
                					end
            					end
					end

						2'b01: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[1][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[1][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[1][x + 1] <= card;
                        						freecells[source[1:0]] <= 6'b000000;  // Empty the source free cell
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == 4'b0001) begin
                        						homecells[1][x] <= card;
                        						freecells[source[1:0]] <= 6'b000000;
                    						end
                					end
            					end	
					end
						2'b10: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[2][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[2][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[2][x + 1] <= card;
                        						freecells[source[1:0]] <= 6'b000000;  // Empty the source free cell
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == 4'b0001) begin
                        						homecells[2][x] <= card;
                        						freecells[source[1:0]] <= 6'b000000;
                    						end
                					end
            					end
					end
						2'b11: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[3][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[3][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[3][x + 1] <= card;
                        						freecells[source[1:0]] <= 6'b000000;  // Empty the source free cell
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == 4'b0001) begin
                        						homecells[3][x] <= card;
                        						freecells[source[1:0]] <= 6'b000000;
                    						end
                					end
            					end
					end
					endcase
				end
			end
		end else if (source[3] == 1'b0) begin
			cardFound = 0;
            		// Find the top card of the source column
            		for (x = 18; x >= 0; x = x - 1) begin
                		if ((piles[source[2:0]][x] != 6'b000000) && !cardFound) begin
                    			card = piles[source[2:0]][x];
                    			card_suit = card[5:4];
                    			card_value = card[3:0];
					cardFound = 1;
				end
			end

                    			// If the destination is a column of the tableau
                    			if (dest[3] == 1'b0) begin
                        			for (x = 18; x >= 0; x = x - 1) begin
                            				if (piles[dest[2:0]][x] != 6'b000000) begin
                                				dest_suit = piles[dest[2:0]][x][5:4];
                                				dest_value = piles[dest[2:0]][x][3:0];
                                				if ((dest_suit[1] != card_suit[1]) && (dest_value == card_value + 1)) begin
                                    					piles[dest[2:0]][x+1] <= card;  // Valid move
									cardPlaced = 1;
                                				end
                            				end else if (x == 0) begin
                                				// Place card in an empty column
                                				piles[dest[2:0]][x] <= card;
								cardPlaced = 1;
								
                            				end
                        			end

                    			// If the destination is a free cell
                    			end else if (dest[3:2] == 2'b10) begin
                        			if (freecells[dest[1:0]] == 6'b000000) begin
                            				freecells[dest[1:0]] <= card;
							cardPlaced = 1;
                        			end

                    			// If the destination is a home cell
                    			end else if (dest[3:2] == 2'b11) begin
                        			case (card_suit)
						2'b00: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[0][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[0][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[0][x + 1] <= card;
                        						cardPlaced = 1;
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == A) begin
                        						homecells[0][x] <= card;
                        						cardPlaced = 1;
                    						end
                					end
            					end
					end

						2'b01: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[1][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[1][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[1][x + 1] <= card;
                        						cardPlaced = 1;
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == A) begin
                        						homecells[1][x] <= card;
                        						cardPlaced = 1;
                    						end
                					end
            					end	
					end
						2'b10: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[2][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[2][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[2][x + 1] <= card;
                        						cardPlaced = 1;
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == A) begin
                        						homecells[2][x] <= card;
                        						cardPlaced = 1;
                    						end
                					end
            					end
					end
						2'b11: begin
						for (x = 12; x >= 0; x = x - 1) begin
                					if (homecells[3][x] != 6'b000000) begin
                    						if (card[3:0] == homecells[3][x][3:0] + 1) begin
                        						// Card value is 1 higher, place the card in the next position
                        						homecells[3][x + 1] <= card;
                        						cardPlaced = 1;
                    						end
                					end else if (x == 0) begin
                    						// If the home cell is empty, place the Ace in the first slot
                    						if (card[3:0] == A) begin
                        						homecells[3][x] <= card;
                        						cardPlaced = 1;
                    						end
                					end
            					end
					end
					endcase
				end
				if (cardPlaced == 1) begin
					for (x = 18; x >= 0; x = x - 1) begin
						if (piles[source[2:0]][x] == card) begin
							piles[source[2:0]][x] <= 6'b000000;
						end
					end
				end
                    	end

		// check win condition
		if (!gameWon) begin
			gameWon = 1;
			for (i = 0; i < 4; i = i + 1) begin
            			for (j = 0; j < 13; j = j + 1) begin
                			if (homecells[i][j] == 6'b000000) begin
						gameWon = 0;
                			end
            			end
        		end
            	end
		if (gameWon) begin
			win <= 1;
		end
	end


endmodule