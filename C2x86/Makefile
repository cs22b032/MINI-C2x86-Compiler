CC = g++
CFLAGS = -O3

all: tac a.out

tac: tac.tab.c tac.yy.c
	$(CC) $(CFLAGS) tac.yy.c tac.tab.c -o tac

tac.tab.c: tac.y
	bison -d tac.y -o tac.tab.c

tac.yy.c: tac.l tac.tab.h
	flex tac.l
	mv lex.yy.c tac.yy.c

a.out: a3.tab.c a3.yy.c
	$(CC) $(CFLAGS) a3.yy.c a3.tab.c -o a.out

a3.tab.c: a3.y
	bison -d a3.y -o a3.tab.c

a3.yy.c: a3.l a3.tab.h
	flex a3.l
	mv lex.yy.c a3.yy.c

clean:
	rm -f tac a3 *.tab.c *.tab.h *.yy.c a.* *.output
