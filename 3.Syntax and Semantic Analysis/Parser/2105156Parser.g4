parser grammar  2105156Parser;

options {
    tokenVocab = 2105156Lexer;
}

@parser::header {
    #include <iostream>
    #include <fstream>
    #include <string>
    #include <cstdlib>
    #include "2105156Lexer.h"
    #include "2105156SymbolTable.h"

    extern std::ofstream parserLogFile;
    extern std::ofstream errorFile;
    extern int syntaxErrorCount;
    extern SymbolTable symbolTable;
}

@parser::members {
    void writeIntoparserLogFile(const std::string message) {
        if (!parserLogFile) {
            std::cout << "Error opening parserLogFile.txt" <<std::endl;
            return;
        }
        parserLogFile << message << std::endl;
        parserLogFile.flush();
    }

    void writeIntoErrorFile(const std::string message) {
        if (!errorFile) {
            std::cout << "Error opening errorFile.txt" << std::endl<<std::endl;
            return;
        }
        errorFile << message << std::endl<<std::endl;
        errorFile.flush();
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
}

start : program
    {
        writeIntoparserLogFile("Line " + std::to_string($program.linecnt) + ": start : program");
         writeIntoparserLogFile("");
        symbolTable.printAllScopeTable();

        writeIntoparserLogFile("Total lines: " + std::to_string($program.linecnt));
        writeIntoparserLogFile("Total errors: " + std::to_string(syntaxErrorCount));
         writeIntoparserLogFile("");
    }
    ;

program returns[std::vector<std::string> program_var,int linecnt]: 
    pg=program un=unit {
         writeIntoparserLogFile("Line " + std::to_string($un.linecnt) + ": program : program unit");
         writeIntoparserLogFile("");
         $program_var = $pg.program_var;
         $program_var.push_back($un.name);
        for(int i=0;i<$program_var.size();i++){
            writeIntoparserLogFile($program_var[i]);
        }
        $linecnt=$un.linecnt;
         writeIntoparserLogFile("");
    }
    | unit {
         writeIntoparserLogFile("Line " + std::to_string($unit.start->getLine()) + ": program : unit");
         writeIntoparserLogFile("");
         writeIntoparserLogFile($unit.name);
         $program_var.push_back($unit.name);
         $linecnt=$unit.start->getLine();
          writeIntoparserLogFile("");
    }
    ;
    
unit returns [std::string name,int linecnt]: 
    vd=var_declaration {
         writeIntoparserLogFile("Line " + std::to_string($vd.start->getLine()) + ": unit : var_declaration");
         writeIntoparserLogFile("");
         writeIntoparserLogFile($vd.final_text);
          writeIntoparserLogFile("");
         $name = $vd.final_text;
         $linecnt=$vd.start->getLine();
    }
     | fn=func_declaration {
         writeIntoparserLogFile("Line " + std::to_string($fn.start->getLine()) + ": unit : func_declaration");
        writeIntoparserLogFile("");
         writeIntoparserLogFile($fn.final_text);
          writeIntoparserLogFile("");
         $name = $fn.final_text;
         $linecnt=$fn.start->getLine();
    }
     | fd=func_definition {
         writeIntoparserLogFile("Line " + std::to_string($fd.linecnt) + ": unit : func_definition");
        writeIntoparserLogFile("");
         writeIntoparserLogFile($fd.name);
         $name = $fd.name;
          writeIntoparserLogFile("");
         $linecnt=$fd.linecnt;
     }
     ;
     
func_declaration returns [std::string final_text]:
    ts=type_specifier ID {
        bool inserted = symbolTable.insert($ID->getText(), "ID",$ts.type);
        if(!inserted) {
            writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Multiple declaration of function " + $ID->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($ID->getLine()) + ": Multiple declaration of function " + $ID->getText());
            syntaxErrorCount++;
        }
        } LPAREN{symbolTable.enter_Scope();} pl=parameter_list{
            
            SymbolInfo* info = symbolTable.getVariableInfo($ID->getText());
           if(info->getFunc()){
            cout<<info->getParam()[0]<<" "<<$pl.parameter_type[0]<<endl;
            cout<<"Line "<< std::to_string($LPAREN->getLine())<<" "<<info->getParam().size()<<" "<<$pl.parameter_type.size()<<endl;
            if(info->getParam().size()!=$pl.parameter_type.size()){
            writeIntoErrorFile("Error at line "+std::to_string($ID->getLine())+": Total number of arguments mismatch with declaration in function "+$ID->getText());
            writeIntoparserLogFile("Error at line "+std::to_string($ID->getLine())+": Total number of arguments mismatch with declaration in function "+$ID->getText());
            syntaxErrorCount++;
            }
           }
        if (info != nullptr) {
             info->setisFunc(1);
        }
        info->paramInsert($pl.parameter_type);
        
        } RPAREN sm=SEMICOLON {
        writeIntoparserLogFile("Line " + std::to_string($RPAREN->getLine()) + ": func_declaration : type_specifier ID LPAREN parameter_list RPAREN SEMICOLON");
        writeIntoparserLogFile("");
        $final_text = $ts.name + " " + $ID->getText() + "(";
        for(int i = 0; i < $pl.parameters.size(); i++) {
            $final_text += $pl.parameters[i];
            if(i < $pl.parameters.size() - 1) {
                $final_text += ",";
            }
        }
        $final_text += ");";
        symbolTable.exit_Scope();
        writeIntoparserLogFile($final_text);
         writeIntoparserLogFile("");
    }
    | t=type_specifier ID LPAREN RPAREN sm=SEMICOLON {
           SymbolInfo* info = symbolTable.getVariableInfo($ID->getText());
           if(info->getFunc()){
            if(info->getParam().size()!=0){
            writeIntoErrorFile("Error at line "+std::to_string($ID->getLine())+": Total number of arguments mismatch with declaration in function "+$ID->getText());
            writeIntoparserLogFile("Error at line "+std::to_string($ID->getLine())+": Total number of arguments mismatch with declaration in function "+$ID->getText());
            syntaxErrorCount++;
            }
           }
        if (info != nullptr) {
             info->setisFunc(1);
        }
          writeIntoparserLogFile("Line " + std::to_string($sm->getLine()) + ": func_declaration : type_specifier ID LPAREN RPAREN SEMICOLON");
           $final_text=$t.name+" ";
            writeIntoparserLogFile("");
           $final_text += $ID->getText()+"();";
           writeIntoparserLogFile($final_text);
            writeIntoparserLogFile("");
           bool inserted=symbolTable.insert($ID->getText(), "ID",$t.type);
             if(!inserted){
                 writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Multiple declaration of function " + $ID->getText());
                 writeIntoparserLogFile("Error at line " + std::to_string($ID->getLine()) + ": Multiple declaration of function " + $ID->getText());
                 syntaxErrorCount++;
             }
    }

    ;
         
func_definition returns[std::string name,int linecnt,int k]: 
    ts=type_specifier id=ID LPAREN {
        bool look=symbolTable.lookUp($id->getText());
        $k=0;
        if(look){
            if(getVariableType($id->getText())!=$ts.type){
             $k=1;
            }
        }
        SymbolInfo* info1 = symbolTable.getVariableInfo($id->getText());
        bool inserted = symbolTable.insert($id->getText(), "ID",$ts.type);
        if(!inserted&&info1!=nullptr&&!info1->getFunc()) {
            writeIntoErrorFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of " + $id->getText());
           writeIntoparserLogFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of " + $id->getText());
            syntaxErrorCount++;
        }
        
        symbolTable.enter_Scope();

    } pl=parameter_list{ 

      SymbolInfo* info = symbolTable.getVariableInfo($id->getText());
           if(info->getFunc()){
            cout<<"Line "<< std::to_string($LPAREN->getLine())<<" "<<info->getParam().size()<<" "<<$pl.parameter_type.size()<<endl;
            if(info->getParam().size()!=$pl.parameter_type.size()){
            writeIntoErrorFile("Error at line "+std::to_string($id->getLine())+": Total number of arguments mismatch with declaration in function "+$id->getText());
            writeIntoparserLogFile("Error at line "+std::to_string($id->getLine())+": Total number of arguments mismatch with declaration in function "+$id->getText());
            syntaxErrorCount++;
            }
           }
        if (info != nullptr) {
             info->setisFunc(1);
        }
        info->paramInsert($pl.parameter_type);
        if($k==1){
           writeIntoErrorFile("Error at line " + std::to_string($id->getLine()) + ": Return type mismatch with function declaration in function " + $id->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($id->getLine()) + ": Return type mismatch with function declaration in function " + $id->getText());
             syntaxErrorCount++;}
             } RPAREN cs=compound_statement {
        writeIntoparserLogFile("Line " + std::to_string($cs.linecnt) + ": func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement");
        writeIntoparserLogFile("");
        std::string log_message=$ts.name;
        log_message+=" "+$id->getText()+"(";
        for(int i=0;i<$pl.parameters.size()-1;i++){
            log_message+=$pl.parameters[i]+",";
        }
        $linecnt=$cs.linecnt;
        if($pl.parameters.size() > 0) {
            log_message+=$pl.parameters[$pl.parameters.size()-1];
        }
        log_message+=")"+$cs.name;
        $name=log_message;
        writeIntoparserLogFile(log_message);
        writeIntoparserLogFile("");
        symbolTable.exit_Scope();
    }
    
    | ts=type_specifier id=ID LPAREN {
        bool inserted = symbolTable.insert($id->getText(), "ID",$ts.type);
           SymbolInfo* info = symbolTable.getVariableInfo($id->getText());
        if (info != nullptr) {
             info->setisFunc(1);
        }
        symbolTable.enter_Scope();
    } RPAREN cs=compound_statement {
        writeIntoparserLogFile("Line " + std::to_string($cs.linecnt) + ": func_definition : type_specifier ID LPAREN RPAREN compound_statement");
       writeIntoparserLogFile("");
        $name=$ts.name+" ";
        $name+=$id->getText()+"()";
        $name+=$cs.name;
        writeIntoparserLogFile($name);
        $linecnt=$cs.linecnt;
         writeIntoparserLogFile("");
         symbolTable.exit_Scope();
    }
     ;              

parameter_list returns [std::vector<std::string> parameters,std::vector<std::string> parameter_type]:
    pl=parameter_list COMMA tc=type_specifier id=ID {
        $parameters = $pl.parameters;
        $parameter_type=$pl.parameter_type;
        $parameters.push_back($tc.name + " " + $id->getText());
        
        std::string log_message;
        for (int i = 0; i < $parameters.size(); i++) {
            log_message += $parameters[i];
            if (i < $parameters.size() - 1) log_message += ",";
        }
        bool inserted=symbolTable.insert($id->getText(),"ID",$tc.type);
        if(!inserted){
            writeIntoErrorFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of parameter " + $id->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of parameter " + $id->getText()+"\n");
            syntaxErrorCount++;
        }
        else{
            $parameter_type.push_back($tc.type);
        }
        writeIntoparserLogFile("Line " + std::to_string($id->getLine()) + ": parameter_list : parameter_list COMMA type_specifier ID");
         writeIntoparserLogFile("");
        writeIntoparserLogFile(log_message);
         writeIntoparserLogFile("");
    }
    | pl=parameter_list COMMA tc=type_specifier {
        $parameters = $pl.parameters;
        $parameter_type=$pl.parameter_type;
        $parameters.push_back($tc.name);

        std::string log_message;
        for (int i = 0; i < $parameters.size(); i++) {
            log_message += $parameters[i];
            if (i < $parameters.size() - 1) log_message += ", ";
        }
        $parameter_type.push_back($tc.type);
        writeIntoparserLogFile("Line " + std::to_string($tc.start->getLine()) + ": parameter_list : parameter_list COMMA type_specifier");
       writeIntoparserLogFile("");
        writeIntoparserLogFile(log_message);
         writeIntoparserLogFile("");
    }
    | tc=type_specifier id=ID {
        $parameters.push_back($tc.name + " " + $id->getText());
        writeIntoparserLogFile("Line " + std::to_string($id->getLine()) + ": parameter_list : type_specifier ID");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($parameters.back());
         writeIntoparserLogFile("");
        bool inserted = symbolTable.insert($id->getText(), "ID",$tc.type);
        if(!inserted) {
            writeIntoErrorFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of parameter " + $id->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of parameter " + $id->getText());
            syntaxErrorCount++;
        }
        $parameter_type.push_back($tc.type);
    }
    | ts=type_specifier {
        $parameters.push_back($ts.name);
        $parameter_type.push_back($ts.type);
        writeIntoparserLogFile("Line " + std::to_string($ts.start->getLine()) + ": parameter_list : type_specifier");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($parameters.back());
     writeIntoparserLogFile("");
     }|ts=type_specifier ADDOP {
         $parameters.push_back($ts.name);
        $parameter_type.push_back($ts.type);
        syntaxErrorCount++;
        syntaxErrorCount++;
        writeIntoErrorFile("Error in Line " + std::to_string($ts.start->getLine()) + ": Syntax Error");
        writeIntoparserLogFile("Error in Line " + std::to_string($ts.start->getLine()) + ": Syntax Error");
     writeIntoErrorFile("Error in Line " + std::to_string($ts.start->getLine()) +  ": 1th parameter's name not given in function definition of var");
     }
    ;
compound_statement returns[std::string name,int linecnt]: 
    LCURL statements RCURL {
         writeIntoparserLogFile("Line " + std::to_string($RCURL->getLine()) + ": compound_statement : LCURL statements RCURL");
          writeIntoparserLogFile("");
         std::string log_message = "{\n";
         for (const auto& stmt : $statements.name) {
             log_message += stmt + "\n";
         }
         log_message += "}";
         $linecnt=$RCURL->getLine();
         $name=log_message;
         writeIntoparserLogFile(log_message);
         writeIntoparserLogFile("");
         symbolTable.printAllScopeTable();
         
         
    }
    | LCURL RCURL {
         writeIntoparserLogFile("Line " + std::to_string($RCURL->getLine()) + ": compound_statement : LCURL RCURL");
         writeIntoparserLogFile("");
        $name = "{\n}";
        $linecnt = $RCURL->getLine();
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
    
    }
    ;
            
var_declaration returns [std::string final_text,std::string var_type]:
    t=type_specifier dl=declaration_list sm=SEMICOLON {
          writeIntoparserLogFile("Line " + std::to_string($sm->getLine()) + ": var_declaration : type_specifier declaration_list SEMICOLON");
           writeIntoparserLogFile("");
           if($t.type=="VOID"){
            syntaxErrorCount++;
            writeIntoErrorFile("Error at line "+std::to_string($sm->getLine()) +": Variable type cannot be void");
            writeIntoparserLogFile("Error at line "+std::to_string($sm->getLine()) +": Variable type cannot be void");
           }
           $final_text=$t.name+" ";
           for(int i=0;i<$dl.variable_list.size()-1;i++){
               $final_text += $dl.variable_list[i]+",";
               int arraycheck=0;
               for(int k=0;k<$dl.variable_list[i].size();k++){
                if($dl.variable_list[i][k]=='['||$dl.variable_list[i][k]==']'){
                    arraycheck=1;
                    break;
                }
               }
               if(arraycheck==0){
                bool look=symbolTable.lookUpsameScope($dl.variable_list[i]);
                if(look){
                  syntaxErrorCount++;
            writeIntoErrorFile("Error at line "+std::to_string($sm->getLine()) +": Multiple declaration of "+$dl.variable_list[i]);
            writeIntoparserLogFile("Error at line "+std::to_string($sm->getLine()) +": Multiple declaration of "+$dl.variable_list[i]);
                }

            bool inserted= symbolTable.insert($dl.variable_list[i],"ID",$t.type);
        //  if(!inserted) {
        //     writeIntoparserLogFile("Error at line " + std::to_string($sm->getLine()) + ": Multiple declaration of " + $dl.variable_list[i]);
        //     writeIntoErrorFile("Error at line " + std::to_string($sm->getLine()) + ": Multiple declaration of " + $dl.variable_list[i]);
        //     syntaxErrorCount++;
        // }
        }
          }
          if(!$dl.variable_list.empty()) {
               $final_text += $dl.variable_list.back()+";";
               int arraycheck=0;
               for(int k=0;k<$dl.variable_list[$dl.variable_list.size()-1].size();k++){
                if($dl.variable_list[$dl.variable_list.size()-1][k]=='['||$dl.variable_list[$dl.variable_list.size()-1][k]==']'){
                    arraycheck=1;
                    break;
                }
               }
                  if(arraycheck==0){
            bool inserted= symbolTable.insert($dl.variable_list.back(),"ID",$t.type);
         if(!inserted) {
            writeIntoparserLogFile("Error at line " + std::to_string($sm->getLine()) + ": Multiple declaration of " + $dl.variable_list.back());
            writeIntoErrorFile("Error at line " + std::to_string($sm->getLine()) + ": Multiple declaration of " + $dl.variable_list.back());
            syntaxErrorCount++;
        }}
          }
           writeIntoparserLogFile($final_text);
           $var_type=$t.name;
            writeIntoparserLogFile("");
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

declaration_list_err returns [std::string error_name]: {
        $error_name = "Error in declaration list";
    }
    ;

type_specifier returns [std::string name, std::string type]    
        : INT {
            $name = "int";
            $type = "INT";  
            std::string name_line = "Line "+std::to_string($INT->getLine())+": type_specifier : INT";
            
             writeIntoparserLogFile(name_line);
              writeIntoparserLogFile("");
             writeIntoparserLogFile($text);
              writeIntoparserLogFile("");
        }
         | FLOAT {
            $name = "float";
            $type = "FLOAT";
            std::string name_line = "Line "+std::to_string($FLOAT->getLine())+": type_specifier : FLOAT";
             
             writeIntoparserLogFile(name_line);
              writeIntoparserLogFile("");
             writeIntoparserLogFile($text);
         writeIntoparserLogFile("");}
         | VOID {
            $name = "void";
            $type = "VOID";
            std::string name_line = "Line "+std::to_string($VOID->getLine())+": type_specifier : VOID";
             writeIntoparserLogFile(name_line);
              writeIntoparserLogFile("");
             writeIntoparserLogFile($text);
              writeIntoparserLogFile("");
        }
         ;
         
declaration_list returns [std::vector<std::string> variable_list]:
    dl=declaration_list COMMA id=ID {
        $variable_list = $dl.variable_list;
        $variable_list.push_back($id->getText());
        std::string log_message = "";
        for (int i = 0; i < $variable_list.size() - 1; i++) {
            log_message += $variable_list[i] + ",";
        }
        if(!$variable_list.empty()) {
            log_message += $variable_list.back();
        }

        writeIntoparserLogFile("Line " + std::to_string($id->getLine()) + ": declaration_list : declaration_list COMMA ID");
         writeIntoparserLogFile("");
        writeIntoparserLogFile(log_message);
         writeIntoparserLogFile("");
    }
    | id=ID {
        $variable_list.push_back($id->getText());
        writeIntoparserLogFile("Line " + std::to_string($id->getLine()) + ": declaration_list : ID");
        writeIntoparserLogFile("");
        if(!$variable_list.empty()) {
            writeIntoparserLogFile($variable_list.back());
        }
    }
    | dl=declaration_list COMMA id=ID LTHIRD CONST_INT RTHIRD {
        $variable_list = $dl.variable_list;
        $variable_list.push_back($id->getText()+"["+$CONST_INT->getText()+"]");
        int arraySize=std::stoi($CONST_INT->getText());
        bool inserted=symbolTable.insertArray($id->getText(), "ID","INT", arraySize);
        if(!inserted){
            writeIntoErrorFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of " + $id->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of " + $id->getText());
            syntaxErrorCount++;
        }
        std::string log_message = "";
        for (int i = 0; i < $variable_list.size() - 1; i++) {
            log_message += $variable_list[i] + ",";
        }
        if(!$variable_list.empty()) {

            log_message += $variable_list.back();
        }
  
        writeIntoparserLogFile("Line " + std::to_string($id->getLine()) + ": declaration_list : declaration_list COMMA ID LTHIRD CONST_INT RTHIRD");
        writeIntoparserLogFile(log_message);
         writeIntoparserLogFile("");
    }
    | id=ID LTHIRD CONST_INT RTHIRD {
        $variable_list.push_back($id->getText()+"["+$CONST_INT->getText()+"]");
        
        writeIntoparserLogFile("Line " + std::to_string($id->getLine()) + ": declaration_list : ID LTHIRD CONST_INT RTHIRD");
        writeIntoparserLogFile("");
        if(!$variable_list.empty()) {
            writeIntoparserLogFile($variable_list.back());
        }
         int arraySize=std::stoi($CONST_INT->getText());
        bool inserted=symbolTable.insertArray($id->getText(), "ID","INT", arraySize);
            if(!inserted) {
            writeIntoErrorFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of " + $id->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($id->getLine()) + ": Multiple declaration of " + $id->getText());
            syntaxErrorCount++;
        }
         writeIntoparserLogFile("");
    }|id1=ID ADDOP id2=ID {
        syntaxErrorCount++;
       writeIntoErrorFile("Error at line " + std::to_string($id1->getLine()) + ": Syntax Error");
            writeIntoparserLogFile("Error at line " + std::to_string($id1->getLine()) + ": Syntax Error");
           
    }
      ;
          
statements returns[std::vector<std::string> name] : 
    st=statement {
    writeIntoparserLogFile("Line " + std::to_string($st.start->getLine()) + ": statements : statement");
    writeIntoparserLogFile("");
    writeIntoparserLogFile($st.name);
     writeIntoparserLogFile("");
    $name.push_back($st.name);
    }
       | sts=statements st=statement {
           $name = $sts.name;
           $name.push_back($st.name);
               writeIntoparserLogFile("Line " + std::to_string($st.start->getLine()) + ": statements : statements statement");
          for(int i=0;i<$sts.name.size();i++){
            writeIntoparserLogFile($sts.name[i]);
          }
          writeIntoparserLogFile($st.name);
           writeIntoparserLogFile("");
       }
       ;
       
statement returns[std::string name,int linecnt]: 
    vd=var_declaration {
        writeIntoparserLogFile("Line " + std::to_string($vd.start->getLine()) + ": statement : var_declaration");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($vd.final_text);
         writeIntoparserLogFile("");
        $name = $vd.final_text;
        $linecnt=$vd.start->getLine();
    }
      | es=expression_statement {
          $name = $es.name;
          $linecnt = $es.linecnt;
          writeIntoparserLogFile("Line " + std::to_string($es.start->getLine()) + ": statement : expression_statement");
          writeIntoparserLogFile("");
         writeIntoparserLogFile($es.name);
          writeIntoparserLogFile("");
      }
      | cs=compound_statement {
        $name = $cs.name;
        $linecnt = $cs.linecnt;
        writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": statement : compound_statement");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
      }
      | FOR LPAREN es1=expression_statement es2=expression_statement expr=expression RPAREN st=statement {
          $name="for("+$es1.name+$es2.name+$expr.name+")"+$st.name;
          $linecnt=$st.linecnt;
          writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");

      }
      | IF LPAREN ex=expression RPAREN st=statement {
         $name="if("+$ex.name+")"+$st.name;
          $linecnt=$st.linecnt;
          writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": statement : IF LPAREN expression RPAREN statement");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
      }
      | IF LPAREN ex=expression RPAREN st1=statement ELSE st2=statement {
          $name="if("+$ex.name+")"+$st1.name+"else "+$st2.name;
          $linecnt=$st2.linecnt;
          writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": statement : IF LPAREN expression RPAREN statement ELSE statement");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
      }
      | WHILE LPAREN ex=expression RPAREN st=statement {
          $name="while("+$ex.name+")"+$st.name;
          $linecnt=$st.linecnt;
          writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": statement : WHILE LPAREN expression RPAREN statement");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
      }
      | PRINTF LPAREN ID RPAREN SEMICOLON {
    $name="printf("+$ID->getText()+");";

    $linecnt=$SEMICOLON->getLine();
    writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": statement : PRINTLN LPAREN ID RPAREN SEMICOLON ");
    writeIntoparserLogFile("");
    SymbolInfo*lookfor=symbolTable.getVariableInfo($ID->getText());
    if(lookfor==nullptr){
        syntaxErrorCount++;
        writeIntoErrorFile("Error at line "+ std::to_string($linecnt) +": Undeclared variable "+$ID->getText());
        writeIntoparserLogFile("Error at line "+ std::to_string($linecnt) +": Undeclared variable "+$ID->getText());
    }
    writeIntoparserLogFile("");
    writeIntoparserLogFile($name);
    writeIntoparserLogFile("");
}
      | RETURN ee=expression SEMICOLON {
         writeIntoparserLogFile("Line " + std::to_string($ee.start->getLine()) + ": statement : RETURN expression SEMICOLON");
         writeIntoparserLogFile("");
         writeIntoparserLogFile("return " + $ee.name + ";");
          writeIntoparserLogFile("");
         $name = "return " + $ee.name + ";";
      }
      ;
      
     // PRINTF:printf;
expression_statement returns[std::string name,int linecnt] : 
    SEMICOLON {
        $name=";";
        $linecnt=$SEMICOLON->getLine();
        writeIntoparserLogFile("Line " + std::to_string($linecnt) + ": expression_statement : SEMICOLON");
         writeIntoparserLogFile("");
        writeIntoparserLogFile($name);
         writeIntoparserLogFile("");
    }       
    | ex=expression SEMICOLON {
        writeIntoparserLogFile("Line " + std::to_string($SEMICOLON->getLine()) + ": expression_statement : expression SEMICOLON");
          writeIntoparserLogFile("");
         writeIntoparserLogFile($ex.name + ";");
          writeIntoparserLogFile("");
         $name=$ex.name+";";
         $linecnt = $SEMICOLON->getLine();
    } 
    ;
      
variable returns[std::string name,std::string type]: 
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
         
         writeIntoparserLogFile("Line " + std::to_string($LTHIRD->getLine()) + ": variable : ID LTHIRD expression RTHIRD");
          writeIntoparserLogFile("");
          SymbolInfo* isAr=symbolTable.getVariableInfo($ID->getText());
          if(isAr!=nullptr&&!isAr->isArray()){
          syntaxErrorCount++;
          writeIntoErrorFile("Error at line "+ std::to_string($LTHIRD->getLine()) +": "+$ID->getText()+" not an array");
          writeIntoparserLogFile("Error at line "+ std::to_string($LTHIRD->getLine()) +": "+$ID->getText()+" not an array");
                    }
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
     
 expression returns [std::string name,std::string type]: 
    le=logic_expression {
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
       }
       ;
            
logic_expression returns[std::string name,std::string type] : 
    re=rel_expression {
            writeIntoparserLogFile("Line " + std::to_string($re.start->getLine()) + ": logic_expression : rel_expression");
          writeIntoparserLogFile("");
            writeIntoparserLogFile($re.name);
             writeIntoparserLogFile("");
            $name = $re.name;
            $type=$re.type;
    }    
         | le1=rel_expression LOGICOP le2=rel_expression {
             writeIntoparserLogFile("Line " + std::to_string($le1.start->getLine()) + ": logic_expression : rel_expression LOGICOP rel_expression");
              writeIntoparserLogFile("");
             $name = $le1.name + $LOGICOP->getText() + $le2.name;
             writeIntoparserLogFile($name);
              writeIntoparserLogFile("");
              if($le1.type=="FLOAT"||$le2.type=="FLOAT"){
            $type="FLOAT";
        }
        else{
            $type="INT";
        }
         }
         ;
rel_expression returns[std::string name,std::string type] : 
    se=simple_expression {
        writeIntoparserLogFile("Line " + std::to_string($se.start->getLine()) + ": rel_expression : simple_expression");
        writeIntoparserLogFile("");
        writeIntoparserLogFile($se.name);
        writeIntoparserLogFile("");
        $name = $se.name;
        $type = $se.type;
    }
    | se1=simple_expression RELOP se2=simple_expression {
        writeIntoparserLogFile("Line " + std::to_string($se1.start->getLine()) + ": rel_expression : simple_expression RELOP simple_expression");
        writeIntoparserLogFile("");
        $name = $se1.name + $RELOP->getText() + $se2.name;
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        if($se1.type == "FLOAT" || $se2.type == "FLOAT") {
            $type = "FLOAT";
        } else {
            $type = "INT";
        }
    }
    ;

simple_expression returns[std::string name,std::string type] : 
    t=term {
        writeIntoparserLogFile("Line " + std::to_string($t.start->getLine()) + ": simple_expression : term");
        writeIntoparserLogFile("");
        writeIntoparserLogFile($t.name);
        writeIntoparserLogFile("");
        $name = $t.name;
        $type = $t.type;
    }
    | se=simple_expression ADDOP t=term {
        writeIntoparserLogFile("Line " + std::to_string($se.start->getLine()) + ": simple_expression : simple_expression ADDOP term");
        writeIntoparserLogFile("");
        $name = $se.name + $ADDOP->getText() + $t.name;
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        if($se.type == "FLOAT" || $t.type == "FLOAT") {
            $type = "FLOAT";
        } else {
            $type = "INT";
        }
    }
    ;

term returns[std::string name,std::string type] : 
    ue=unary_expression {
        writeIntoparserLogFile("Line " + std::to_string($ue.start->getLine()) + ": term : unary_expression");
        writeIntoparserLogFile("");
        writeIntoparserLogFile($ue.name);
        writeIntoparserLogFile("");
        $name = $ue.name;
        $type = $ue.type;
    }
    | t=term MULOP ue=unary_expression {
        writeIntoparserLogFile("Line " + std::to_string($t.start->getLine()) + ": term : term MULOP unary_expression");
        writeIntoparserLogFile("");

        $name = $t.name + $MULOP->getText() + $ue.name;
        if($MULOP->getText()=="%"&&($t.type!="INT"||$ue.type!="INT")){
            syntaxErrorCount++;
            writeIntoErrorFile("Error at line "+std::to_string($t.start->getLine())+": Non-Integer operand on modulus operator");
        writeIntoparserLogFile("Error at line "+std::to_string($t.start->getLine())+": Non-Integer operand on modulus operator");
        }
        if($MULOP->getText()=="%"&&($ue.type=="VOID")){
            syntaxErrorCount++;
            writeIntoErrorFile("Error at line "+std::to_string($t.start->getLine())+": Void function used in expression");
        writeIntoparserLogFile("Error at line "+std::to_string($t.start->getLine())+": Void function used in expression");
        }
        if($MULOP->getText()=="%"&&($ue.name=="0")){
           syntaxErrorCount++;
         writeIntoErrorFile("Error at line "+std::to_string($t.start->getLine())+": Modulus by Zero");
        writeIntoparserLogFile("Error at line "+std::to_string($t.start->getLine())+": Modulus by Zero");
        
        }
        writeIntoparserLogFile("");
         writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        if($t.type == "FLOAT" || $ue.type == "FLOAT") {
            $type = "FLOAT";
        } else {
            $type = "INT";
        }if($MULOP->getText()=="%"){
            $type="INT";
        }

    }
    ;

unary_expression returns[std::string name,std::string type] : 
    ADDOP ue=unary_expression {
        writeIntoparserLogFile("Line " + std::to_string($ADDOP->getLine()) + ": unary_expression : ADDOP unary_expression");
        writeIntoparserLogFile("");
        $name = $ADDOP->getText() + $ue.name;
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = $ue.type;
    }
    | NOT ue=unary_expression {
        writeIntoparserLogFile("Line " + std::to_string($NOT->getLine()) + ": unary_expression : NOT unary_expression");
        writeIntoparserLogFile("");
        $name = $NOT->getText() + $ue.name;
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = $ue.type;
    }
    | f=factor {
        writeIntoparserLogFile("Line " + std::to_string($f.start->getLine()) + ": unary_expression : factor");
        writeIntoparserLogFile("");
        writeIntoparserLogFile($f.name);
        writeIntoparserLogFile("");
        $name = $f.name;
        $type = $f.type;
    }
    ;

factor returns[std::string name,std::string type] : 
    v=variable {
        writeIntoparserLogFile("Line " + std::to_string($v.start->getLine()) + ": factor : variable");
        writeIntoparserLogFile("");
        writeIntoparserLogFile($v.name);
        writeIntoparserLogFile("");
        $name = $v.name;
        $type = $v.type;
    }
    | ID LPAREN al=argument_list RPAREN {
        writeIntoparserLogFile("Line " + std::to_string($ID->getLine()) + ": factor : ID LPAREN argument_list RPAREN");
        writeIntoparserLogFile("");
        $name = $ID->getText() + "(";
        for(int i = 0; i < $al.arg_list.size(); i++) {
            $name += $al.arg_list[i];
            if(i < $al.arg_list.size() - 1) {
                $name += ",";
            }
        }
        $name += ")";
        SymbolInfo *info2=symbolTable.getVariableInfo($ID->getText());
        if(info2!=nullptr){
          vector<string>infovec=info2->getParam();
          vector<string>argu=$al.arg_types;
          if(argu.size()==infovec.size()){
          for(int i=0;i<infovec.size();i++){
            if(infovec[i]!=argu[i]){
                syntaxErrorCount++;
                writeIntoErrorFile("Error at line "+std::to_string($ID->getLine()) +":"+std::to_string(i)+" st argument mismatch in function "+$ID->getText());
                writeIntoparserLogFile("Error at line "+std::to_string($ID->getLine()) +":"+std::to_string(i)+" st argument mismatch in function "+$ID->getText());
            }
          }
          }

        }
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");


        SymbolInfo* info = symbolTable.getVariableInfo($ID->getText());
           if(info!=nullptr&&info->getFunc()){
            cout<<"Line "<< std::to_string($LPAREN->getLine())<<" "<<info->getParam().size()<<" "<<endl;
            if(info->getParam().size()!=$al.arg_list.size()){
            writeIntoErrorFile("Error at line "+std::to_string($ID->getLine())+": Total number of arguments mismatch with declaration in function "+$ID->getText());
            writeIntoparserLogFile("Error at line "+std::to_string($ID->getLine())+": Total number of arguments mismatch with declaration in function "+$ID->getText());
            syntaxErrorCount++;
            }
           }


        if(!symbolTable.lookUp($ID->getText())) {
            writeIntoErrorFile("Error at line " + std::to_string($ID->getLine()) + ": Undeclared function " + $ID->getText());
            writeIntoparserLogFile("Error at line " + std::to_string($ID->getLine()) + ": Undeclared function " + $ID->getText());
            syntaxErrorCount++;
        }
        SymbolInfo* gettype=symbolTable.getVariableInfo($ID->getText());
        if(gettype!=nullptr){
            $type=gettype->getVarType();
        }
        else{
        $type = "INT"; }
    }
    | LPAREN ex=expression RPAREN {
        writeIntoparserLogFile("Line " + std::to_string($LPAREN->getLine()) + ": factor : LPAREN expression RPAREN");
        writeIntoparserLogFile("");
        $name = "(" + $ex.name + ")";
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = $ex.type;
    }
    | CONST_INT {
        writeIntoparserLogFile("Line " + std::to_string($CONST_INT->getLine()) + ": factor : CONST_INT");
        writeIntoparserLogFile("");
        $name = $CONST_INT->getText();
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = "INT";
    }
    | CONST_FLOAT {
        writeIntoparserLogFile("Line " + std::to_string($CONST_FLOAT->getLine()) + ": factor : CONST_FLOAT");
        writeIntoparserLogFile("");
        $name = $CONST_FLOAT->getText()+"0";
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = "FLOAT";
    }
    | v=variable INCOP {
        writeIntoparserLogFile("Line " + std::to_string($INCOP->getLine()) + ": factor : variable INCOP");
        writeIntoparserLogFile("");
        $name = $v.name + $INCOP->getText();
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = $v.type;
    }
    | v=variable DECOP {
        writeIntoparserLogFile("Line " + std::to_string($DECOP->getLine()) + ": factor : variable DECOP");
        writeIntoparserLogFile("");
        $name = $v.name + $DECOP->getText();
        writeIntoparserLogFile($name);
        writeIntoparserLogFile("");
        $type = $v.type;
    }
    ;

argument_list returns[std::vector<std::string> arg_list,std::vector<std::string> arg_types] : 
    args=arguments {
        writeIntoparserLogFile("Line " + std::to_string($args.start->getLine()) + ": argument_list : arguments");
        writeIntoparserLogFile("");
        $arg_list = $args.arg_list;
        std::string log_message = "";
        $arg_types=$args.types;
        for(int i = 0; i < $arg_list.size(); i++) {
            log_message += $arg_list[i];
            if(i < $arg_list.size() - 1) {
                log_message += ",";
            }
        }
        writeIntoparserLogFile(log_message);
        writeIntoparserLogFile("");
    }
    |  {
        writeIntoparserLogFile("Line " + std::to_string(getCurrentToken()->getLine()) + ": argument_list : ");
        writeIntoparserLogFile("");
        writeIntoparserLogFile("");
        writeIntoparserLogFile("");
    }
    ;

arguments returns[std::vector<std::string> arg_list,std::vector<std::string>types] : 
    args=arguments COMMA le=logic_expression {
        writeIntoparserLogFile("Line " + std::to_string($le.start->getLine()) + ": arguments : arguments COMMA logic_expression");
        writeIntoparserLogFile("");
        $arg_list = $args.arg_list;
        $types=$args.types;
        $types.push_back($le.type);
        $arg_list.push_back($le.name);
        std::string log_message = "";
        for(int i = 0; i < $arg_list.size(); i++) {
            log_message += $arg_list[i];
            if(i < $arg_list.size() - 1) {
                log_message += ",";
            }
        }
        writeIntoparserLogFile(log_message);
        writeIntoparserLogFile("");
    }
    | le=logic_expression {
        $types.push_back($le.type);
        writeIntoparserLogFile("Line " + std::to_string($le.start->getLine()) + ": arguments : logic_expression");
        writeIntoparserLogFile("");
        $arg_list.push_back($le.name);
        writeIntoparserLogFile($le.name);
        writeIntoparserLogFile("");
    }
    ;
   