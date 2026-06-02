parser grammar C2105156Parser;

options {
    tokenVocab = C2105156Lexer;
}

@parser::header {
    #include <iostream>
    #include <fstream>
    #include <string>
    #include <cstdlib>
    #include "C2105156Lexer.h"
    #include "2105156SymbolTable.h"
    extern std::ofstream parserLogFile;
    extern std::ofstream errorFile;
    extern int syntaxErrorCount;
    extern SymbolTable symbolTable;
}

@parser::members {
    std::ofstream dataSegment;
    std::ofstream codeSegment;
    bool insideMain = false;
    bool isglobal = true;
    int globalVarCount=0;
    int localVarCount=0;
    int labelCount = 0;
    int offset=0;
    int lastelse=1;
    int isFunc=0;
    int paramOffset=0;
    int paramCount=2;
    std::stack<int>FuncReturnCounter;
    std::stack<int>callerCounter;
    std::map<std::string, std::string> looping;
    std::string mainFunctionTerminate; 
    std::stack<int>paramSave;
    std::string temp;
    std::string elseTemp="else_label";
    std::string whileLoop;
    int fix=1; 
    int funcfix=1;
    int callfix=1;
    int functionEndOffset=0;
    int whileLooopAssignment=0;
    std::string newLebel(){
        return "@L"+std::to_string(labelCount++);
    }
   void optimizeCode(){
    ifstream codeSegmentIn("final_output.asm");
    ofstream optimizeOut("optimized_code.asm", ios::out);
    vector<string> lines;
    string line;

    while (getline(codeSegmentIn, line))
    {
        lines.push_back(line);
    }
    
    for (int i = 0; i < lines.size(); i++)
    {
        bool optimized = false;
        if (i + 1 < lines.size() && lines[i].size() >= 6 && lines[i + 1].size() >= 6)
        {
            if (lines[i].substr(2, 3) == "MOV" && lines[i + 1].substr(2, 3) == "MOV")
            {
                string line1 = lines[i].substr(6);
                string line2 = lines[i + 1].substr(6);
                int delIndex1 = line1.find(",");
                int delIndex2 = line2.find(",");
                
                if (delIndex1 != string::npos && delIndex2 != string::npos)
                {
                    string reg1_1 = line1.substr(0, delIndex1);
                    string reg1_2 = line1.substr(delIndex1 + 1);
                    string reg2_1 = line2.substr(0, delIndex2);
                    string reg2_2 = line2.substr(delIndex2 + 1);
                    reg1_1.erase(0, reg1_1.find_first_not_of(" \t"));
                    reg1_1.erase(reg1_1.find_last_not_of(" \t") + 1);
                    reg1_2.erase(0, reg1_2.find_first_not_of(" \t"));
                    reg1_2.erase(reg1_2.find_last_not_of(" \t") + 1);
                    reg2_1.erase(0, reg2_1.find_first_not_of(" \t"));
                    reg2_1.erase(reg2_1.find_last_not_of(" \t") + 1);
                    reg2_2.erase(0, reg2_2.find_first_not_of(" \t"));
                    reg2_2.erase(reg2_2.find_last_not_of(" \t") + 1);
                    if (reg1_1 == reg2_2 && reg1_2 == reg2_1)
                    {
                        optimizeOut << lines[i] << endl;
                        optimizeOut << "\t\t; Second MOV " << reg2_1 << "," << reg2_2 << " deleted (redundant)" << endl;
                        i++;
                        optimized = true;
                    }
                }
            }
        }
        if (!optimized && i + 1 < lines.size() && lines[i].size() >= 7 && lines[i + 1].size() >= 6)
        {
            if (lines[i].substr(2, 4) == "PUSH" && lines[i + 1].substr(2, 3) == "POP")
            {
                string pushReg = lines[i].substr(7);
                string popReg = lines[i + 1].substr(6);
                pushReg.erase(0, pushReg.find_first_not_of(" \t"));
                pushReg.erase(pushReg.find_last_not_of(" \t") + 1);
                popReg.erase(0, popReg.find_first_not_of(" \t"));
                popReg.erase(popReg.find_last_not_of(" \t") + 1);
                
                if (pushReg == popReg)
                {
                    optimizeOut << "\t\t; Redundant PUSH/POP " << pushReg << " optimized" << endl;
                    i++;
                    optimized = true;
                }
            }
        }
        
        if (!optimized && lines[i].size() >= 6)
        {
            if (lines[i].substr(2, 3) == "SUB")
            {
                string operands = lines[i].substr(6);
                int commaPos = operands.find(",");
                if (commaPos != string::npos)
                {
                    string operand2 = operands.substr(commaPos + 1);
                    operand2.erase(0, operand2.find_first_not_of(" \t"));
                    operand2.erase(operand2.find_last_not_of(" \t") + 1);
                    
                    if (operand2 == "0")
                    {
                        optimizeOut << "\t\t; SUB with 0 optimized" << endl;
                        optimized = true;
                    }
                }
            }
        }
        if (!optimized && lines[i].size() >= 6)
        {
            if (lines[i].substr(2, 3) == "ADD")
            {
                string operands = lines[i].substr(6);
                int commaPos = operands.find(",");
                if (commaPos != string::npos)
                {
                    string operand2 = operands.substr(commaPos + 1);
                    operand2.erase(0, operand2.find_first_not_of(" \t"));
                    operand2.erase(operand2.find_last_not_of(" \t") + 1);
                    
                    if (operand2 == "0")
                    {
                        optimizeOut << "\t\t; ADD with 0 optimized" << endl;
                        optimized = true;
                    }
                }
            }
        }
        if (!optimized && lines[i].size() >= 6)
        {
            if (lines[i].substr(2, 3) == "MUL")
            {
                string operands = lines[i].substr(6);
                int commaPos = operands.find(",");
                if (commaPos != string::npos)
                {
                    string operand2 = operands.substr(commaPos + 1);
                    operand2.erase(0, operand2.find_first_not_of(" \t"));
                    operand2.erase(operand2.find_last_not_of(" \t") + 1);
                    
                    if (operand2 == "1")
                    {
                        optimizeOut << "\t\t; MUL with 1 optimized" << endl;
                        optimized = true;
                    }
                }
            }
        }
        if (!optimized && lines[i].size() >= 6)
        {
            if (lines[i].substr(2, 3) == "DIV")
            {
                string operands = lines[i].substr(6);
                int commaPos = operands.find(",");
                if (commaPos != string::npos)
                {
                    string operand2 = operands.substr(commaPos + 1);
                    operand2.erase(0, operand2.find_first_not_of(" \t"));
                    operand2.erase(operand2.find_last_not_of(" \t") + 1);
                    
                    if (operand2 == "1")
                    {
                        optimizeOut << "\t\t; DIV with 1 optimized" << endl;
                        optimized = true;
                    }
                }
            }
        }
        
        if (!optimized)
        {
            optimizeOut << lines[i] << endl;
        }
    }
    
    optimizeOut.close();
    codeSegmentIn.close();
}
    void initializeFiles() {
        dataSegment.open("output.asm", std::ios::out);
        codeSegment.open("code_temp.asm", std::ios::out);
        if (!dataSegment.is_open()) {
            std::cerr << "Error opening output.asm for data segment" << std::endl;
        }
        if (!codeSegment.is_open()) {
            std::cerr << "Error opening code_temp.asm for code segment" << std::endl;
        }
    }
    
    void closeFiles() {
        if (dataSegment.is_open()) {
            dataSegment.close();
        }
        if (codeSegment.is_open()) {
            codeSegment.close();
        }
    }
    
    void finalizeAssemblyFile() {
        closeFiles();

        std::ofstream finalFile("final_output.asm", std::ios::out);
        std::ifstream dataFile("output.asm");
        std::ifstream codeFile("code_temp.asm");
        
        if (finalFile.is_open() && dataFile.is_open() && codeFile.is_open()) {

            std::string line;
            while (std::getline(dataFile, line)) {
                finalFile << line << std::endl;
            }
            finalFile << ".CODE" << std::endl;
            while (std::getline(codeFile, line)) {
                finalFile << line << std::endl;
            }
            std::string printingFunc="\t\tnew_line proc\n\t\tpush ax\n\t\tpush dx\n\t\tmov ah,2\n\t\tmov dl,0Dh\n\t\tint 21h\n\t\tmov ah,2\n\t\tmov dl,0Ah\n\t\tint 21h\n\t\tpop dx\n \t\tpop ax\n\t\tret\n new_line endp\nprint_output proc  ;print what is in ax\n\t\tpush ax\n\t\tpush bx\n\t\tpush cx\n \t\tpush dx\n\t\tpush si\n\t\tlea si,number\n\t\tmov bx,10\n\t\tadd si,4\n\t\tcmp ax,0\n\t\tjnge negate\n print:\n \t\txor dx,dx\n \t\tdiv bx\n \t\tmov [si],dl\n \t\tadd [si],'0'\n \t\tdec si\n\t\tcmp ax,0\n\t\tjne print\n\t\tinc si\n\t\tlea dx,si\n\t\tmov ah,9\n\t\tint 21h\n\t\tpop si\n\t\tpop dx\n\t\tpop cx\n\t\tpop bx\n\t\tpop ax\n \t\tret\n\t\tnegate:\n\t\tpush ax\n\t\tmov ah,2\n\t\tmov dl,'-'\n\t\tint 21h\n\t\tpop ax\n\t\tneg ax\n\t\tjmp print\n print_output endp";
            finalFile<<printingFunc<<std::endl;
            finalFile << "END main" << std::endl;
        }
        
        dataFile.close();
        codeFile.close();
        finalFile.close();
       optimizeCode();
    }

    void writeIntoparserLogFile(const std::string message) {
        if (!parserLogFile) {
            std::cout << "Error opening parserLogFile.txt" << std::endl;
            return;
        }
        parserLogFile << message << std::endl;
        parserLogFile.flush();
    }

    void writeIntoErrorFile(const std::string message) {
        if (!errorFile) {
            std::cout << "Error opening errorFile.txt" << std::endl;
            return;
        }
        errorFile << message << std::endl;
        errorFile.flush();
    }

    void dataSegmentWrite(const std::string &line) {
        if (!dataSegment.is_open()) {
            std::cerr << "Error: dataSegment file is not open" << std::endl;
            return;
        }
        dataSegment << line << std::endl;
        dataSegment.flush();
    }
    
    void codeSegmentWrite(const std::string &line) {
        if (!codeSegment.is_open()) {
            std::cerr << "Error: codeSegment file is not open" << std::endl;
            return;
        }
        codeSegment << line << std::endl;
        codeSegment.flush();
    }

    std::string getVariableType(const std::string& varName) {
        SymbolInfo* info = symbolTable.getVariableInfo(varName);
        if (info != nullptr) {
            return info->getVarType();
        }
        return "INT";
    }
    
    bool isArray(const std::string& varName) {
        SymbolInfo* info = symbolTable.getVariableInfo(varName);
        if (info != nullptr) {
            return info->isArray();
        }
        return false;
    }



    std::string relopToIns(std::string relop){
        if(relop == "==") return "JE";
        else if(relop == "!=") return "JNE";
        else if(relop == "<") return "JL";
        else if(relop == "<=") return "JLE";
        else if(relop == ">") return "JG";
        else if(relop == ">=") return "JGE";
        return "";
    }






}

start : {
         FuncReturnCounter.push(-1);
         callerCounter.push(0);
        initializeFiles();
        dataSegmentWrite(".MODEL SMALL");
        dataSegmentWrite(".STACK 100h");
        dataSegmentWrite(".DATA");
        dataSegmentWrite("number DB \"00000$\"");
    }program {
        writeIntoparserLogFile("Parsing completed successfully with " + std::to_string(syntaxErrorCount) + " syntax errors.");
        finalizeAssemblyFile();
    }
    ;

program : program unit 
        | unit
        ;

unit : var_declaration
     | func_declaration
     | func_definition
     ;

func_declaration 
    : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON
    | type_specifier ID LPAREN RPAREN SEMICOLON
    ;

func_definition 
    : type_specifier ID {
     paramCount=2;
    paramOffset=0;
    offset=0;
        if(!symbolTable.lookUp($ID->getText())){
            symbolTable.insert($ID->getText(),"FUNCTION", $type_specifier.type);
        }      
    }LPAREN{
        symbolTable.enter_Scope();
    } pl=parameter_list RPAREN {
    isglobal = false;
    int paramCounthere = $pl.paramCount;
   // codeSegmentWrite(";param count there is : "+to_string(paramCounthere));
       symbolTable.getVariableInfo($ID->getText())->setParamCount(paramCounthere*2);
       paramCount=paramCounthere*2+4;
      // codeSegmentWrite(";param count is : "+to_string(paramCount));
       mainFunctionTerminate = newLebel();
       codeSegmentWrite("\t" + $ID->getText() + " PROC");
       if($ID->getText() == "main") {
            insideMain = true;
            codeSegmentWrite("\t\tMOV AX, @DATA");
            codeSegmentWrite("\t\tMOV DS, AX");
        }
        else{
            insideMain = false;
            funcfix++;
            codeSegmentWrite("\t\tPUSH BP");
        }
        codeSegmentWrite("\t\tMOV BP, SP");
    }compound_statement {
         if($ID->getText() == "main") {

            codeSegmentWrite("\t\t" + mainFunctionTerminate + ":");
            codeSegmentWrite("\t\tMOV AH, 4CH");
            codeSegmentWrite("\t\tINT 21H");
            codeSegmentWrite("\t" + $ID->getText() + " ENDP");
        } 
        else{
            codeSegmentWrite("\t\tPOP AX");
             if(functionEndOffset!=0){
                codeSegmentWrite("\t\t ADD SP,"+to_string(functionEndOffset));
                functionEndOffset=0;
            }
            codeSegmentWrite("\t\tPOP BP");
            codeSegmentWrite("\t\tRET");
            codeSegmentWrite("\t" + $ID->getText() + " ENDP");
        }
        funcfix--;
        paramOffset=0;
        paramCount=2;
        symbolTable.exit_Scope();
    }
    | type_specifier ID LPAREN RPAREN {
       isglobal = false;
       mainFunctionTerminate = newLebel();
       codeSegmentWrite("\t" + $ID->getText() + " PROC");
       if($ID->getText() == "main") {
            insideMain = true;
            offset=0;
            codeSegmentWrite("\t\tMOV AX, @DATA");
            codeSegmentWrite("\t\tMOV DS, AX");
        }
        else{
            insideMain = false;
            codeSegmentWrite("\t\tPUSH BP");
        }
        codeSegmentWrite("\t\tMOV BP, SP");
        if(!symbolTable.lookUp($ID->getText())){
            symbolTable.insert($ID->getText(),"FUNCTION",$type_specifier.type);
        }
    } compound_statement {
       if($ID->getText() == "main") {
            codeSegmentWrite("\t\t" + mainFunctionTerminate + ":");
            codeSegmentWrite("\t\tMOV AH, 4CH");
            codeSegmentWrite("\t\tINT 21H");
            codeSegmentWrite("\t" + $ID->getText() + " ENDP");
        } 
        else{
            
            codeSegmentWrite("\t\tPOP BP");
              if(functionEndOffset!=0){
                codeSegmentWrite("\t\t ADD SP,"+to_string(functionEndOffset));
                functionEndOffset=0;
            }
            codeSegmentWrite("\t\tRET");
            codeSegmentWrite("\t" + $ID->getText() + " ENDP");
        }
    }
    ;

parameter_list returns [int paramCount]:
    pl=parameter_list COMMA tc=type_specifier id=ID {
        $paramCount=$pl.paramCount+1;
        bool inserted=symbolTable.insert($id->getText(),"ID",$tc.type);
        if(!inserted){
        }
        else{
            paramOffset += 2;
            symbolTable.getVariableInfo($id->getText())->setOffset(paramOffset);
            symbolTable.getVariableInfo($id->getText())->setParam(true);
        }
    }
    | pl=parameter_list COMMA tc=type_specifier {
        $paramCount=$pl.paramCount;
    }
    | tc=type_specifier id=ID {
        bool inserted = symbolTable.insert($id->getText(), "ID",$tc.type);
        $paramCount = 1;
        paramOffset += 2;
         symbolTable.getVariableInfo($id->getText())->setOffset(paramOffset);
        symbolTable.getVariableInfo($id->getText())->setParam(true);

    }
    | ts=type_specifier {
        $paramCount = 1;
     };



compound_statement 
    : LCURL{
        symbolTable.enter_Scope();
    } statements RCURL {
        if (insideMain) {
            insideMain = false;
        }
        symbolTable.exit_Scope();
    }
    | LCURL RCURL {
        if (insideMain) {
            insideMain = false;
        }
    }
    ;

var_declaration 
    : t=type_specifier dl=declaration_list sm=SEMICOLON {
         codeSegmentWrite("; line count is "+to_string($sm->getLine()));
        writeIntoparserLogFile(
            std::string("Variable Declaration: type_specifier declaration_list ") +
            std::to_string($sm->getType()) +
            " at line " + std::to_string($sm->getLine())
        );

        writeIntoparserLogFile("type_specifier name_line: " + $t.name_line);
     
       /****************all the declared variable are putting into symbolTable here ***************/

        for(int i = 0; i < $dl.variable_list.size(); i++){
            int arraycheck = 0;
            for(int k = 0; k < $dl.variable_list[i].size(); k++){
                if($dl.variable_list[i][k]=='[' || $dl.variable_list[i][k]==']'){
                    arraycheck = 1;
                    break;
                }
            }
            if(arraycheck == 0){
                bool inserted = symbolTable.insert($dl.variable_list[i], "ID", $t.type);
                if(isglobal){
                    dataSegmentWrite($dl.variable_list[i] + " DW 0");
                    symbolTable.getVariableInfo($dl.variable_list[i])->setGlobal(true);
                }
                else{
                    offset += 2;
                    functionEndOffset+=2;
                    symbolTable.getVariableInfo($dl.variable_list[i])->setOffset(offset);
                    codeSegmentWrite("\t\tSUB SP, 2");
                }
            }
        }
/*****************************************************************************/
    }

    | t=type_specifier de=declaration_list_err sm=SEMICOLON {
        writeIntoErrorFile(
            std::string("Line# ") + std::to_string($sm->getLine()) +
            " with error name: " + $de.error_name +
            " - Syntax error at declaration list of variable declaration"
        );

        syntaxErrorCount++;
    }
    ;

declaration_list_err returns [std::string error_name] 
    : {
        $error_name = "Error in declaration list";
    }
    ;

type_specifier returns [std::string name_line, std::string type] 
    : INT {
        $name_line = "type: INT at line " + std::to_string($INT->getLine());
        $type = "INT";
    }
    | FLOAT {
        $name_line = "type: FLOAT at line " + std::to_string($FLOAT->getLine());
        $type = "FLOAT";
    }
    | VOID {
        $name_line = "type: VOID at line " + std::to_string($VOID->getLine());
        $type = "VOID";
    }
    ;

declaration_list returns [std::vector<std::string> variable_list]:
     dl=declaration_list COMMA id=ID{
        $variable_list = $dl.variable_list;
        $variable_list.push_back($id->getText());
     }
    | declaration_list COMMA ID LTHIRD CONST_INT RTHIRD
    | id=ID {
         $variable_list.push_back($id->getText());
    }
    | ID LTHIRD CONST_INT RTHIRD{
            int arraySize=std::stoi($CONST_INT->getText());
             codeSegmentWrite("; line count is "+to_string($ID->getLine()));
        bool inserted=symbolTable.insertArray($ID->getText(), "ID","INT", arraySize);
                if(isglobal){
                    dataSegmentWrite($ID->getText() + " DW "+to_string(arraySize)+" DUP(0)");
                    symbolTable.getVariableInfo($ID->getText())->setGlobal(true);
                }
                else{
                    offset +=2;
                    functionEndOffset+=arraySize*2;
                    symbolTable.getVariableInfo($ID->getText())->setOffset(offset);
                    offset+=(arraySize-1)*2;
                    codeSegmentWrite("\t\tSUB SP, "+to_string(arraySize*2));
                }
    }
    ;

statements 
    : statement
    | statements statement
    ;

statement 
    : var_declaration{
        lastelse = 0;
    }
    | expression_statement{
    lastelse = 0;
    }

    | compound_statement{lastelse = 0;}
    | FOR {
         codeSegmentWrite("; line count is "+to_string($FOR->getLine()));
        looping.clear();
    }LPAREN expression_statement{
     looping["forCondition"] = newLebel();
     looping["forStatement"] = newLebel();
     looping["forUpdate"] = newLebel();
     looping["forEnd"] = newLebel();
     //codeSegmentWrite("POP AX");
     codeSegmentWrite("\t\t"+looping["forCondition"]+":");
    } expression_statement 
    {
    codeSegmentWrite("\t\tPOP AX");
    codeSegmentWrite("\t\tCMP AX, 0");
    codeSegmentWrite("\t\tJE " + looping["forEnd"]);
    codeSegmentWrite("\t\tJMP " + looping["forStatement"]);
    codeSegmentWrite("\t\t" + looping["forUpdate"] + ":");
    }
    expression{
    codeSegmentWrite("\t\tPOP AX");
     codeSegmentWrite("\t\tJMP "+looping["forCondition"]);
        codeSegmentWrite("\t\t" + looping["forStatement"] + ":");

    } RPAREN statement{
        codeSegmentWrite("\t\tJMP "+ looping["forUpdate"]);
        codeSegmentWrite("\t\t" + looping["forEnd"] + ":");
    }
    | IF{
        lastelse=1;
    } LPAREN expression RPAREN {
        temp = newLebel();
        if(fix==1){
            elseTemp = newLebel();
            fix=0;

        }
        codeSegmentWrite("\t\tPOP AX");
        codeSegmentWrite("\t\tCMP AX, 0");
        codeSegmentWrite("\t\tJE " + temp);
    } statement {
        codeSegmentWrite("\t\t" + temp + ":");
    }
    |IF {lastelse=1;}LPAREN expression RPAREN {
           temp = newLebel();
            if(fix==1){
            elseTemp = newLebel();
            fix=0;
            
        }
        codeSegmentWrite("\t\tPOP AX");
        codeSegmentWrite("\t\tCMP AX, 0");
        codeSegmentWrite("\t\tJE " + temp);
} statement{
    codeSegmentWrite("\t\tJMP " + elseTemp);
    codeSegmentWrite("\t\t" + temp + ":");
} ELSE statement {
   if(lastelse==0){
    lastelse = 1;
    fix=1;
   // codeSegmentWrite( elseTemp + ":"+"; i am at the last else");
   }
  
}


    | WHILE LPAREN{
         codeSegmentWrite("; line count is "+to_string($LPAREN->getLine()));
    whileLoop = newLebel();
    codeSegmentWrite(whileLoop + ":");

    } expression RPAREN {
         codeSegmentWrite("; line count is "+to_string($RPAREN->getLine()));
    codeSegmentWrite("\t\tPOP AX");
    if(whileLooopAssignment==1){
    codeSegmentWrite("\t\tADD AX, 1");
    whileLooopAssignment=0;
    }
    codeSegmentWrite("\t\tCMP AX, 0");
    codeSegmentWrite("\t\tJE " + whileLoop + "_end");
    }statement{
        codeSegmentWrite("\t\tJMP " + whileLoop);
        codeSegmentWrite(whileLoop + "_end:");

    }




    | PRINTLN LPAREN ID{
         codeSegmentWrite("; line count is "+to_string($ID->getLine()));
    SymbolInfo *info = symbolTable.getVariableInfo($ID->getText());
    if(info!=nullptr && info->getGlobal()){
        codeSegmentWrite("\t\tMOV AX, " + $ID->getText());
        codeSegmentWrite("\t\tCALL print_output");
        codeSegmentWrite("\t\tCALL new_line");
    }
    else if(info!=nullptr){
        int offset = info->getOffset();
        if(info->getParams()){
            codeSegmentWrite("\t\tMOV AX, [BP+" + std::to_string(paramCount-offset) + "]");
        }
        else{
           // codeSegmentWrite(";caught from here?");
            codeSegmentWrite("\t\tMOV AX, [BP-" + std::to_string(offset) + "]");
        }
        codeSegmentWrite("\t\tCALL print_output");
        codeSegmentWrite("\t\tCALL new_line");
    }
    else{
        writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Undeclared variable " + $ID->getText());
        syntaxErrorCount++;
    }
} RPAREN SEMICOLON
    | RETURN{
        FuncReturnCounter.push(funcfix);
    } expression SEMICOLON{
        FuncReturnCounter.pop();
    }
    ;
expression_statement 
    : SEMICOLON
    | expression SEMICOLON{
         codeSegmentWrite("; line count is "+to_string($SEMICOLON->getLine()));
        if(whileLooopAssignment==1){
            codeSegmentWrite("\t\tPOP AX");
            whileLooopAssignment=0;
        }
    }
    ;

variable returns[std::string name,std::string type,int arrayIndex,std::string arrayname]: 
    ID { 
        writeIntoparserLogFile("Line " + std::to_string($ID->getLine()) + ": variable : ID");
        writeIntoparserLogFile("");
        $name = $ID->getText();
         
        if(!symbolTable.lookUp($name)){
             writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Undeclared variable " + $ID->getText());
                writeIntoparserLogFile("Error at line " + std::to_string($ID->getLine()) + ": Undeclared variable " + $ID->getText());
               
                syntaxErrorCount++;
                $type = "INT";
        }
        else{
         $type=getVariableType($name);
        }
        SymbolInfo* info = symbolTable.getVariableInfo($name);
        if(info && info->isArray()){
            writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Type mismatch, "+$ID->getText()+" is an array");
            writeIntoparserLogFile("Error at line " + std::to_string($ID->getLine()) + ": Type mismatch, "+$ID->getText()+" is an array");
            syntaxErrorCount++;
        }
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
        
       
    }
     | ID LTHIRD ex=expression RTHIRD {
         $arrayIndex=$ex.arrayIndex;
         writeIntoparserLogFile("Line " + std::to_string($LTHIRD->getLine()) + ": variable : ID LTHIRD expression RTHIRD");
          writeIntoparserLogFile("");
          SymbolInfo* isAr=symbolTable.getVariableInfo($ID->getText());
          if(isAr!=nullptr&&!isAr->isArray()){
          syntaxErrorCount++;
          writeIntoErrorFile("Error at line "+ std::to_string($LTHIRD->getLine()) +": "+$ID->getText()+" not an array");
          writeIntoparserLogFile("Error at line "+ std::to_string($LTHIRD->getLine()) +": "+$ID->getText()+" not an array");
                    }
         $arrayname=$ID->getText();
         $name = $ID->getText() + "[" + $ex.name + "]"; 
         if($ex.type!="INT"){
           writeIntoparserLogFile("Error at line "+std::to_string($ID->getLine())+ ": Expression inside third brackets not an integer");
            writeIntoErrorFile("Error at line "+std::to_string($ID->getLine())+": Expression inside third brackets not an integer");
            syntaxErrorCount++;
         }
         if(!symbolTable.lookUp($ID->getText())){
            writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Undeclared variable " + $ID->getText());
            syntaxErrorCount++;
            $type = "INT"; 
         }
         else if(!isArray($ID->getText())){
                writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Variable " + $ID->getText() + " is not an array");
            syntaxErrorCount++;
            $type = getVariableType($ID->getText());
         }
         else{
            $type=getVariableType($ID->getText());
         }
         writeIntoparserLogFile($ID->getText() + "[" + $ex.name + "]");
          writeIntoparserLogFile("");
    }
     ;

expression returns [std::string name,std::string type,int arrayIndex]: 
    le=logic_expression {
          $arrayIndex=$le.arrayIndex;
            writeIntoparserLogFile("Line " + std::to_string($le.start->getLine()) + ": expression : logic expression");
             writeIntoparserLogFile("");
            writeIntoparserLogFile($le.name);
            $name = $le.name;
             writeIntoparserLogFile("");
            $type=$le.type;
    }

       | vr=variable ASSIGNOP le=logic_expression {
        writeIntoparserLogFile("Line " + std::to_string($le.start->getLine()) + ": expression : variable ASSIGNOP logic_expression");
        $name=$vr.name+$ASSIGNOP->getText()+$le.name;
        if( $vr.type=="INT"&& $le.type=="FLOAT"){
            writeIntoErrorFile("Error at line "+std::to_string($le.start->getLine())+": Type Mismatch");
            writeIntoparserLogFile("Error at line "+std::to_string($le.start->getLine())+": Type Mismatch");
            syntaxErrorCount++;
        }
        if($le.type=="VOID"){
             writeIntoErrorFile("Error at line "+std::to_string($le.start->getLine())+": Void function used in expression");
            writeIntoparserLogFile("Error at line "+std::to_string($le.start->getLine())+": Void function used in expression");
            syntaxErrorCount++;
        }
        writeIntoparserLogFile($vr.name+$ASSIGNOP->getText()+$le.name);
         writeIntoparserLogFile("");
        whileLooopAssignment=0;
        SymbolInfo* varInfo = symbolTable.getVariableInfo($vr.name);
        if(!varInfo){
            varInfo=symbolTable.getVariableInfo($vr.arrayname);
        }
        if(varInfo && varInfo->getGlobal()&&!varInfo->isArray()){
            codeSegmentWrite("\t\tPOP AX");
            codeSegmentWrite("\t\tMOV " + $vr.name + ", AX");
        }
        else if(varInfo && varInfo->getGlobal()&&varInfo->isArray()){
    
                codeSegmentWrite("\t\tPOP AX");
                codeSegmentWrite("\t\tMOV " + $vr.arrayname + "[" + std::to_string($vr.arrayIndex * 2) + "], AX");
                codeSegmentWrite("\t\tPOP AX");
        }
        else if(varInfo){
            int offset = varInfo->getOffset();
        
            if(FuncReturnCounter.top()!=funcfix&&(callerCounter.top()!=callfix)){
            codeSegmentWrite("\t\tPOP AX");
            }
            else if(callerCounter.top()==callfix&&callfix!=1){
                callerCounter.pop();
                callfix--;
            }
            if(varInfo->getParams()){
             codeSegmentWrite("\t\tMOV [BP+" + std::to_string(paramCount-offset) + "], AX");
            }
            if(varInfo->isArray()) {
                    int arrayOffset = offset + ($vr.arrayIndex * 2);
                    codeSegmentWrite("\t\tMOV [BP-" + std::to_string(arrayOffset) + "], AX");
                    codeSegmentWrite("\t\tPOP AX");
                }
            else{
            codeSegmentWrite("\t\tMOV [BP-" + std::to_string(offset) + "], AX");
        }
        $type = $vr.type;
       }}
       ;

logic_expression returns [std::string name, std::string type,int arrayIndex]:
    re=rel_expression {
        $name = $re.name;
        $arrayIndex=$re.arrayIndex;
        $type = $re.type;
    }
    | re1=rel_expression LOGICOP re2=rel_expression {
        $name = $re1.name + $LOGICOP->getText() + $re2.name;
        $type = "INT";
        std::string trueLabel = newLebel();
        std::string falseLabel = newLebel();
        std::string endLabel = newLebel();
        whileLooopAssignment=0;
        codeSegmentWrite("\t\tPOP BX");
        codeSegmentWrite("\t\tPOP AX");
        
        if($LOGICOP->getText() == "&&") {
            codeSegmentWrite("\t\tCMP AX, 0");
            codeSegmentWrite("\t\tJE " + falseLabel);
            codeSegmentWrite("\t\tCMP BX, 0");
            codeSegmentWrite("\t\tJE " + falseLabel);
            codeSegmentWrite("\t\tPUSH 1");
            codeSegmentWrite("\t\tJMP " + endLabel);
            codeSegmentWrite(falseLabel + ":");
            codeSegmentWrite("\t\tPUSH 0");
            codeSegmentWrite(endLabel + ":");
        } else if($LOGICOP->getText() == "||") {
            codeSegmentWrite("\t\tCMP AX, 0");
            codeSegmentWrite("\t\tJNE " + trueLabel);
            codeSegmentWrite("\t\tCMP BX, 0");
            codeSegmentWrite("\t\tJNE " + trueLabel);
            codeSegmentWrite("\t\tPUSH 0");
            codeSegmentWrite("\t\tJMP " + endLabel);
            codeSegmentWrite(trueLabel + ":");
            codeSegmentWrite("\t\tPUSH 1");
            codeSegmentWrite(endLabel + ":");
        }
    }
    ;

rel_expression returns [std::string name,std::string type,int arrayIndex]:
    se=simple_expression {
        $name = $se.name;
        $type = $se.type;
        $arrayIndex=$se.arrayIndex;
    }
    | se1=simple_expression RELOP se2=simple_expression {
        $name = $se1.name + $RELOP->getText() + $se2.name;
        $type = "INT";
        std::string op=relopToIns($RELOP->getText());
        std::string trueLabel = newLebel();
        std::string falseLabel = newLebel(); 

        codeSegmentWrite("\t\tPOP BX");
        codeSegmentWrite("\t\tPOP AX");
        codeSegmentWrite("\t\tCMP AX, BX");
        codeSegmentWrite("\t\t" + op + " " + trueLabel);
        codeSegmentWrite("\t\tPUSH 0");
        codeSegmentWrite("\t\tJMP " + falseLabel);
        codeSegmentWrite(trueLabel + ":");
        codeSegmentWrite("\t\tPUSH 1");
        codeSegmentWrite(falseLabel + ":");
         whileLooopAssignment=0;
    }
    ;

simple_expression returns [std::string name,std::string type,int arrayIndex]:
    t=term {
        $name = $t.name;
        $type = $t.type;
        $arrayIndex=$t.arrayIndex;
    }
    | se=simple_expression ADDOP t=term {
        $name = $se.name + $ADDOP->getText() + $t.name;
        if($se.type == "FLOAT" || $t.type == "FLOAT"){
            $type = "FLOAT";
        } else {
            $type = "INT";
        }
        
        codeSegmentWrite("\t\tPOP BX");
        if(FuncReturnCounter.top()!=funcfix&&(callerCounter.top()!=callfix)){
        codeSegmentWrite("\t\tPOP AX");
        }
        else if(callerCounter.top()==callfix&&callfix!=1){
            callerCounter.pop();
            callfix--;
        }
        if($ADDOP->getText() == "+"){
            codeSegmentWrite("\t\tADD AX, BX");
        } else {
            codeSegmentWrite("\t\tSUB AX, BX");
        }
        codeSegmentWrite("\t\tPUSH AX");

        whileLooopAssignment=0;
    }
    ;

term returns [std::string name,std::string type,int arrayIndex]
:  ue=unary_expression {
        $arrayIndex=$ue.arrayIndex;
        $name = $ue.name;
        $type = $ue.type;
    }
    | t=term MULOP ue=unary_expression {
        $name = $t.name + $MULOP->getText() + $ue.name;
        if($t.type == "FLOAT" || $ue.type == "FLOAT"){
            $type = "FLOAT";
        } else {
            $type = "INT";
        }
        codeSegmentWrite("\t\tPOP BX");
        if(FuncReturnCounter.top()!=funcfix&&callerCounter.top()!=callfix){
        codeSegmentWrite("\t\tPOP AX");}
        else if(callerCounter.top()==callfix&&callfix!=1){
            callerCounter.pop();
            callfix--;
            
        }
        if($MULOP->getText() == "*"){
            codeSegmentWrite("\t\tCWD");
            codeSegmentWrite("\t\tMUL BX");
            codeSegmentWrite("\t\tPUSH AX");
        } else {
            codeSegmentWrite("\t\tCWD");
            codeSegmentWrite("\t\tDIV BX");
            codeSegmentWrite("\t\tPUSH DX");
        }
        whileLooopAssignment=0;
    }
    ;

unary_expression returns [std::string name,std::string type,int arrayIndex]:
    ADDOP ue=unary_expression {
        $name = $ADDOP->getText() + $ue.name;
        $type = $ue.type;
        
        if($ADDOP->getText() == "-"){
            codeSegmentWrite("\t\tPOP AX");
            codeSegmentWrite("\t\tNEG AX");
            codeSegmentWrite("\t\tPUSH AX");
        }
        whileLooopAssignment=0;
    }
    | NOT ue=unary_expression {
        $name = $NOT->getText() + $ue.name;
        $type = "INT";
    }
    | f=factor {
        $arrayIndex=$f.arrayIndex;
        $name = $f.name;
        $type = $f.type;
    }
    ;
    
factor returns [std::string name,std::string type,int arrayIndex]:
    vr=variable {
        $name = $vr.name;
        $type = $vr.type;
        SymbolInfo* varInfo = symbolTable.getVariableInfo($vr.name);
        if(!varInfo){
            varInfo=symbolTable.getVariableInfo($vr.arrayname);
        }
        if(varInfo && varInfo->getGlobal()&&!varInfo->isArray()){
            codeSegmentWrite("\t\tMOV AX, " + $vr.name);
            codeSegmentWrite("\t\tPUSH AX");
        } 
        else if(varInfo && varInfo->getGlobal()&&varInfo->isArray()){
             codeSegmentWrite("\t\tPOP AX");
            codeSegmentWrite("\t\tMOV AX, " + $vr.arrayname+ "[" + std::to_string($vr.arrayIndex * 2) + "]");
            codeSegmentWrite("\t\tPUSH AX");
        }
        
        else if(varInfo) {
            int offset = varInfo->getOffset();
            if(varInfo->getParams()){
               codeSegmentWrite("\t\tMOV AX, [BP+"+std::to_string(paramCount-offset) + "]");
                codeSegmentWrite("\t\tPUSH AX");
             }
            else if(varInfo->isArray()){
                int newIndex=offset+($vr.arrayIndex*2);
                codeSegmentWrite("\t\tPOP AX");
            codeSegmentWrite("\t\tMOV AX, [BP-" + std::to_string(newIndex) + "]");
            codeSegmentWrite("\t\tPUSH AX");
             }
            else{
                
            codeSegmentWrite("\t\tMOV AX, [BP-" + std::to_string(offset) + "]");
            codeSegmentWrite("\t\tPUSH AX");
            }
        }
        whileLooopAssignment=0;

    }
    | ID {
        paramSave.push(paramCount);
        if(getVariableType($ID->getText())!="VOID"){
        callfix++;
        }
       
    }LPAREN argument_list RPAREN {
        $name = $ID->getText() + "(" + $argument_list.name + ")";
        $type = getVariableType($ID->getText());
        whileLooopAssignment=0;
         codeSegmentWrite("\t\tCALL " + $ID->getText());
         paramCount=symbolTable.getVariableInfo($ID->getText())->getParamCount();
         paramCount=paramCount-2;
         codeSegmentWrite("\t\t ADD SP ,"+to_string(paramCount));
         paramCount = paramSave.top();
         paramSave.pop(); 
         if(getVariableType($ID->getText())!="VOID"){
         callerCounter.push(callfix);}
        
    }
    | LPAREN ex=expression RPAREN {
        $name = "(" + $ex.name + ")";
        $type = $ex.type;
        whileLooopAssignment=0;
    }
    | CONST_INT {
        $arrayIndex=std::stoi($CONST_INT->getText());
        $name = $CONST_INT->getText();
        $type = "INT";
        codeSegmentWrite("\t\tMOV AX, " + $CONST_INT->getText());
        codeSegmentWrite("\t\tPUSH AX");
        whileLooopAssignment=0;
    }
    | CONST_FLOAT {
        $name = $CONST_FLOAT->getText();
        $type = "FLOAT";
        whileLooopAssignment=0;
    }
    | vr=variable INCOP {
        $name = $vr.name + $INCOP->getText();
        $type = $vr.type;
          $name = $vr.name + $INCOP->getText();
        $type = $vr.type;
        SymbolInfo* varInfo = symbolTable.getVariableInfo($vr.name);
        if(!varInfo){
            varInfo=symbolTable.getVariableInfo($vr.arrayname);
        }
        if(varInfo && varInfo->getGlobal()&&!varInfo->isArray()){
            
            codeSegmentWrite("\t\tMOV AX, " + $vr.name);
            codeSegmentWrite("\t\tADD AX,1");
            codeSegmentWrite("\t\tMOV " + $vr.name + ", AX");
        }
         if(varInfo && varInfo->getGlobal()&&varInfo->isArray()){
            codeSegmentWrite("\t\tPOP AX");
            std::string newIndex=to_string($vr.arrayIndex*2);
            codeSegmentWrite("\t\tMOV AX, " + $vr.arrayname+"["+newIndex+"]");
            codeSegmentWrite("\t\tADD AX,1");
            codeSegmentWrite("\t\tMOV " + $vr.arrayname +"["+newIndex+"], AX");
        }
        
        
         else if(varInfo) {
            int offset = varInfo->getOffset();
            if(varInfo->getParams()){
                codeSegmentWrite("\t\tMOV AX, [BP+"+std::to_string(paramCount-offset) + "]");
                codeSegmentWrite("\t\tADD AX,1");  
                codeSegmentWrite("\t\tMOV [BP+" + std::to_string(paramCount-offset) + "], AX");
            }
            else{
            codeSegmentWrite("\t\tMOV AX, [BP-" + std::to_string(offset) + "]");
            codeSegmentWrite("\t\tADD AX,1");
            codeSegmentWrite("\t\tMOV [BP-" + std::to_string(offset) + "], AX");}
        }
        codeSegmentWrite("\t\tPUSH AX");
        whileLooopAssignment=1;
    }
    | vr=variable DECOP {
        $name = $vr.name + $DECOP->getText();
        $type = $vr.type;
        SymbolInfo* varInfo = symbolTable.getVariableInfo($vr.name);
        if(varInfo && varInfo->getGlobal()){
            codeSegmentWrite("\t\tMOV AX, " + $vr.name);
            codeSegmentWrite("\t\tSUB AX,1");
            codeSegmentWrite("\t\tMOV " + $vr.name + ", AX");
        } else if(varInfo) {
            int offset = varInfo->getOffset();
            if(varInfo->getParams()){

                codeSegmentWrite("\t\tMOV AX, [BP+"+std::to_string(paramCount-offset) + "]");
                 codeSegmentWrite("\t\tSUB AX,1");
            codeSegmentWrite("\t\tMOV [BP+" + std::to_string(paramCount-offset) + "], AX");
           
            }
            codeSegmentWrite("\t\tMOV AX, [BP-" + std::to_string(offset) + "]");
            codeSegmentWrite("\t\tSUB AX,1");
            codeSegmentWrite("\t\tMOV [BP-" + std::to_string(offset) + "], AX");
        }
        codeSegmentWrite("\t\tPUSH AX");
        whileLooopAssignment=1;
    }
    ;

argument_list returns [std::string name]:
    args=arguments {
        $name = $args.name;
    }
    | {
        $name = "";
    }
    ;

arguments returns [std::string name]:
    args=arguments COMMA le=logic_expression {
        $name = $args.name + "," + $le.name;
    }
    | le=logic_expression {
        $name = $le.name;
    }
    ;