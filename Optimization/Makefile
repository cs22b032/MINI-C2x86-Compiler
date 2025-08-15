a.out : y.tab.c lex.yy.c
	g++ -g -O3 lex.yy.c y.tab.c

y.tab.c: a4.y 
	yacc -d a4.y

lex.yy.c: a4.l y.tab.h
	lex a4.l

clean:
	@rm *.yy.c *tab.h *.tab.c a.out
	
