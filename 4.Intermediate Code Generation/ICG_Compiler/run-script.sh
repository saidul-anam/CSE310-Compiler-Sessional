antlr4 -v 4.13.2 -Dlanguage=Cpp C2105156Lexer.g4
antlr4 -v 4.13.2 -Dlanguage=Cpp C2105156Parser.g4
g++ -std=c++17 -w -I/usr/local/include/antlr4-runtime -c C2105156Lexer.cpp C2105156Parser.cpp Ctester.cpp
g++ -std=c++17 -w C2105156Lexer.o C2105156Parser.o Ctester.o -L/usr/local/lib/ -lantlr4-runtime -o Ctester.out -pthread
LD_LIBRARY_PATH=/usr/local/lib ./Ctester.out $1
