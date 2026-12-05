# Based on a Makefile by H. Derycke
# Edited to :
#	* added -Wno-misleading-indentation
#	* added util/tree.h as dependancy

CC = clang
CFLAGS = -Wall -Wno-misleading-indentation
LDFLAGS=

all: exp-tpc

exp-tpc: exp-tpc.tab.o exp-tpc.yy.o util/tree.o
	$(CC) -o $@ $^ $(LDFLAGS)

exp-tpc.tab.c exp-tpc.tab.h &: exp-tpc.y
	bison -d $<

exp-tpc.yy.c: exp-tpc.l exp-tpc.tab.h
	flex -o $@ $<


util/tree.o: util/tree.c util/tree.h
exp-tpc.tab.o: util/tree.h
exp-tpc.yy.o: util/tree.h

clean:
	rm *.o *.h *.c util/*.o exp-tpc