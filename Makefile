CC = g++

CFlags = -Wall -g

all: mgrep

mgrep: main.o
	$(CC) $(CFLAGS) main.o funcitons.o -o mgrep

main.o: main.cpp
	$(CC) $(CFLAGS) -c main.cpp -o main.o

clean:
	rm -f *.o mgrep

