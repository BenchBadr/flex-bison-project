# added -Wno-misleading-indentation
# to fix warnings

CC = clang
CFLAGS = -Wall -Wno-misleading-indentation
LDFLAGS =

all: bin/tpcas

bin/tpcas: obj/tpcas.tab.o obj/tpcas.yy.o obj/tree.o obj/help.o
	$(CC) -o $@ $^ $(LDFLAGS)

tpcas.tab.c tpcas.tab.h &: src/tpcas.y
	bison -d $<

tpcas.yy.c: src/tpcas.l tpcas.tab.h
	flex -o $@ $<

obj/tree.o: src/tree.c src/tree.h
	$(CC) $(CFLAGS) -c src/tree.c -o obj/tree.o

obj/help.o: src/help.c src/help.h
	$(CC) $(CFLAGS) -c src/help.c -o obj/help.o

obj/tpcas.tab.o: tpcas.tab.c tpcas.tab.h src/tree.h
	$(CC) $(CFLAGS) -c tpcas.tab.c -o $@

obj/tpcas.yy.o: tpcas.yy.c tpcas.tab.h src/tree.h
	$(CC) $(CFLAGS) -c tpcas.yy.c -o $@

clean:
	rm -f obj/*.o *.h *.c bin/tpcas tpcas.output