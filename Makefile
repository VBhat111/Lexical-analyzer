
all: iterative non_iterative

iterative: a6it_roll.l
	flex a6it_roll.l
	gcc -o a6it_roll lex.yy.c -lfl
	@echo "Enter input file for iterative lexer:"; \
	read file; \
	./a6it_roll < $$file > it_output.txt

non_iterative: a6nit_roll.l
	flex a6nit_roll.l
	gcc -o a6nit_roll lex.yy.c -lfl
	@echo "Enter input file for non-iterative lexer:"; \
	read file; \
	./a6nit_roll < $$file > nit_output.txt

clean:
	rm -f a6it_roll a6nit_roll lex.yy.c it_output.txt nit_output.txt

.PHONY: all clean iterative non_iterative
