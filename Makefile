# added -Wno-misleading-indentation
# to fix warnings

CC = clang
CFLAGS = -Wall -Wno-misleading-indentation
LDFLAGS =

all: tpcas

tpcas: tpcas.tab.o tpcas.yy.o tree.o
	$(CC) -o $@ $^ $(LDFLAGS)

tpcas.tab.c tpcas.tab.h &: src/tpcas.y
	bison -d $<

tpcas.yy.c: src/tpcas.l tpcas.tab.h
	flex -o $@ $<

tree.o: src/tree.c src/tree.h
	$(CC) $(CFLAGS) -c src/tree.c -o tree.o

tpcas.tab.o: src/tree.h
tpcas.yy.o: src/tree.h

clean:
	rm -f *.o *.h *.c tpcas tpcas.output