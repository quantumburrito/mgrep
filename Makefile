CC = g++

CFlags = -Wall -g
DIRECTORY = ./src
all: mgrep

mgrep: ./src/main.o
	$(CC) $(CFLAGS) ./src/main.o -o mgrep

main.o: ./src/main.cpp
	$(CC) $(CFLAGS) -c ./src/main.cpp -o ./src/main.o

clean:
	rm -f ./src/*.o mgrep

