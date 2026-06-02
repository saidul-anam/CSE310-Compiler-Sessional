
#include <iostream>
#include <fstream>
#include <string>
#include <map>
using namespace std;
class SymbolInfo{
public:
string name;
string type;
SymbolInfo *next;
SymbolInfo(string name,string type){
    this->name=name;
    this->type=type;
    this->next=nullptr;
}
SymbolInfo(SymbolInfo &other){
    this->name=other.name;
    this->type=other.type;
    this->next=other.next;
}
string getName(){
    return name;
}
string getType(){
    return type;
}
SymbolInfo * getNext(){
    return next;
}
void setName(string name){
    this->name=name;
}
void setType(string type){
    this->type=type;
}
void setNext(SymbolInfo* next){
    this->next=next;
}



};
class ScopeTable{
    static int variable;
    SymbolInfo **table;
    ScopeTable *parent;
    int tableSize;
    string id;
    int childCount;
    int hitCount;
    int calcHash(string key){
        return SDBMHash(key,tableSize)%tableSize;
    }
    //# 1 hash function
    unsigned int SDBMHash ( string str , unsigned int num_buckets ) {
        unsigned int hash = 0;
         unsigned int len = str . length () ;
        
         for ( unsigned int i = 0; i < len ; i ++)
         {
         hash = (( str [ i ]) + ( hash << 6) + ( hash << 16) - hash ) ;
         }
        
     return hash%num_buckets ;
         }
   //# 2  hash function
         unsigned int APHash(string str, unsigned int num_buckets) {
            unsigned long hash = 0;
            for (size_t i = 0; i < str.length(); i++) {
                char c = str[i];
                if ((i & 1) == 0) {
                    hash ^= ((hash << 7) ^ c ^ (hash >> 3));
                } else {
                    hash ^= (~((hash << 11) ^ c ^ (hash >> 5)));
                }
                hash %= num_buckets;
            }
            return hash;
        }
        
  //# 3 hash function
  
  unsigned int RSHash(string str, unsigned int num_buckets) {
    unsigned int b = 378551;
    unsigned int a = 63689;
    unsigned long hash = 0;

    for (char c : str) {
        hash = hash * a + c;
        a = a * b;
        hash %= num_buckets;
    }

    return hash;
}
//# 4 hash function
unsigned int BKDRHash(string str, unsigned int num_buckets) {
    unsigned int seed = 1313;
    unsigned long hash = 0;
    for (char c : str) {
        hash = (hash * seed + c) % num_buckets;
    }
    return hash;
}unsigned int DJB2Hash(string str, unsigned int num_buckets) {
    unsigned long hash = 5381;
    for (char c : str) {
        hash = ((hash << 5) + hash) + c;
    }
    return hash%num_buckets;
}



public:
ScopeTable(int n,ScopeTable *parent){
    childCount=0;
    tableSize=n;
    hitCount=0;
    table=new SymbolInfo*[tableSize];
    for(int i=0;i<tableSize;i++){
        table[i]=nullptr;
    }
    this->parent=parent;
    id="";
    if(parent!=nullptr){
        variable++;
        parent->childCount++;
         id=parent->id+"."+to_string(parent->childCount);
    }
    else{
        id="1";
        variable=1;
    }

}

~ScopeTable(){
    for(int i=0;i<tableSize;i++){
        if(table[i]!=nullptr){
            SymbolInfo *temp=table[i];
            while(temp!=nullptr){
                SymbolInfo *curr=temp;
                temp=temp->next;
                delete curr;}}}
    delete [] table;
            }

            ScopeTable *getParent(){
                return parent;
            }
    
  string getId(){
    return id;
  }
        bool Insert(string name,string type){

            int id=calcHash(name);
            if(table[id]==nullptr){
                table[id]=new SymbolInfo(name,type);
                return true;
            }
        SymbolInfo *current=table[id];
        SymbolInfo *prev=nullptr;
        int pos=0;
        if(current!=nullptr){
            this->hitCount++;
        }
        while(current!=nullptr){
            if(current->name==name){
                this->hitCount=this->hitCount-1;
                cout<<"< "<<name<< " : "<<type<<" >" <<" already exists in ScopeTable# "<<this->getId()<<" at position "<<id<<", "<<pos<<endl<<endl;
          return false;
        }
        pos++;
        prev=current;
        current=current->next;
        }
        prev->setNext(new SymbolInfo(name,type));
        return true;}


        SymbolInfo *Lookup(string name){
            int id=calcHash(name);
            SymbolInfo *current=table[id];
            int pos=0;
            while(current!=nullptr){
                if(current->name==name){
                     cout<<"'"<<name<<"' found in ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos+1<<endl;
                return current;
                }
                pos++;
                current=current->getNext();
            }
            return nullptr;
        }
        bool Delete(string name){
        int id=calcHash(name);
        SymbolInfo *current=table[id];
        SymbolInfo *prev=nullptr;
        int pos=0;
        while(current!=nullptr){
            if(current->name==name){
               if(prev==nullptr){
                table[id]=current->getNext();
               }
               else{
                prev->setNext(current->getNext());
               }
               delete current;
               cout<<"\tDeleted '"<<name<<"' from ScopeTable# "<<this->getId()<<" at position "<<id+1<<", "<<pos+1<<endl;
               return true;
            }
            pos++;
            prev=current;
            current=current->getNext();
        }
        cout<<"\tNot found in the current ScopeTable"<<endl;
      return false;
        }

        void print(int tab){
            string s="";
            for(int i=0;i<tab;i++){
             s+="\t";
            }
         cout<<"ScopeTable # "<<this->getId()<<endl;
            for(int i=0;i<tableSize;i++){
                 SymbolInfo *temp=table[i];
                 int k=0;
                 if(temp!=nullptr) {cout<<i<<" --> ";
                    k=1;}
                 while(temp!=nullptr){
                  cout<<"< "<<temp->getName()<<" : "<<temp->getType()<<" >";
                  temp=temp->getNext();
                 }
               if(k==1){cout<<endl;}
            }
        }
        int getHitCount(){
            return hitCount;
        }

};
int ScopeTable::variable = 0; 
class SymbolTable{
   
    ScopeTable *currentScopeTable;
    int scopeTableSize;
    public:
    SymbolTable(int scopeTableSize){
        this->scopeTableSize=scopeTableSize;
        currentScopeTable=new ScopeTable(scopeTableSize,nullptr);
    }
    ~SymbolTable(){
        ScopeTable *temp=currentScopeTable;
        while(temp!=nullptr){
            currentScopeTable=currentScopeTable->getParent();
            delete temp;
            temp=currentScopeTable;
        }
    }
   void enter_Scope(){
    currentScopeTable=new ScopeTable(scopeTableSize,currentScopeTable);
   }
   ScopeTable *getCurrentScopeTable(){
    return currentScopeTable;
   }
   void exit_Scope(){
    if(currentScopeTable==nullptr){
        return;
    }
    ScopeTable *temp=currentScopeTable;
    currentScopeTable=currentScopeTable->getParent();
    delete temp;
}

bool insert(string name,string type){
    if(currentScopeTable==nullptr){
        currentScopeTable=new ScopeTable(scopeTableSize,nullptr);

    }
 return currentScopeTable->Insert(name,type);
}

bool remove(string name){
    if(currentScopeTable==nullptr){

        return false;
    }
    else{
        return currentScopeTable->Delete(name);
    }
}

SymbolInfo *lookup(string name){
    if(currentScopeTable==nullptr){
        return nullptr;
    }
    SymbolInfo *symbolInfo=currentScopeTable->Lookup(name);
    if(symbolInfo==nullptr){
     //maybe it's not in this scopetable 
     //let's go to parent
     ScopeTable *temp=currentScopeTable->getParent();
     while(temp!=nullptr){
        symbolInfo=temp->Lookup(name);
        if(symbolInfo!=nullptr){
            break;
        }
        temp=temp->getParent();
     }
    }
    if(symbolInfo==nullptr){
        cout<<"\t'"<<name<<"' not found in any of the ScopeTables"<<endl;
    }
    return symbolInfo;
}
void printCurrentScopeTable(){
    if(currentScopeTable==nullptr){
        return;
    }
    currentScopeTable->print(1);
}

void printAllScopeTable(){
    ScopeTable *temp=currentScopeTable;
    int tab=1;
    while(temp!=nullptr){
        temp->print(tab);
        temp=temp->getParent();
        tab++;
    }
    cout<<endl;

}
int gethitCount(){
    int x=0;
    ScopeTable *temp=currentScopeTable;
    while(temp!=nullptr){
        x+=temp->getHitCount();
        temp=temp->getParent();
    }
    return x;
}
int getCurrentHitCount(){
    return currentScopeTable->getHitCount();
}
};
extern ofstream logfile;


extern SymbolTable symboltable;
map<char, string> escapeCharMap = {
    {'n', "\n"},
    {'t', "\t"},
    {'\\', "\\"},
    {'\'', "\'"},
    {'a', "\a"},
    {'f', "\f"},
    {'r', "\r"},
    {'b', "\b"}, 
    {'v', "\v"},
    {'0', "\0"},
    {'\"', "\""},
};
void logPrint(int line, string token, string lexeme, bool newline=true) {
    cout <<"Line no " << line << ": Token <" << token << "> Lexeme " << lexeme << " found";
    if(newline) cout<<endl<<endl;
}

void printToken(ofstream &tokenout, string token, string lexeme) {
    tokenout << "<" << token << ", " << lexeme << "> ";
}

void addKeyword(ofstream &tokenout, int linecnt, string keyword, string token) {
    logPrint(linecnt, token, keyword);
    tokenout << "<" << token << "> ";
}

void addConstNumber(ofstream &tokenout, int linecnt, string token, string number) {
    logPrint(linecnt, token, number);
    printToken(tokenout, token, number);
    if(symboltable.insert(number, token)) {
        symboltable.printAllScopeTable();
    }
}

void addConstChar(ofstream &tokenout, int linecnt, string character, string token) {
    logPrint(linecnt, token, character, false);
    string ch = "";
    ch += character[1];
    cout << " --> " << "<" << token << ", " << ch << ">" << endl << endl;
    printToken(tokenout, token, ch);

    if(symboltable.insert(character, token)) {
        symboltable.printAllScopeTable();
    }
}

void addConstEscapeChar(ofstream &tokenout, int linecnt, string escapeChar, string token) {
    logPrint(linecnt, token, escapeChar, false);
    string ch = escapeCharMap[escapeChar[2]];
    cout << " --> " << "<" << token << ", " << ch << ">" << endl << endl;
    printToken(tokenout, token, ch);

    if(symboltable.insert(escapeChar, token)) {
        symboltable.printAllScopeTable();
    }
}

void addOperator(ofstream &tokenout, int linecnt, string operatorType, string token) {
    logPrint(linecnt, token, operatorType);
    printToken(tokenout, token, operatorType);
}

void addPunctuator(ofstream &tokenout, int linecnt, string punctuatorType, string token) {
    logPrint(linecnt, token, punctuatorType);
    printToken(tokenout, token, punctuatorType);
}

void addId(ofstream &tokenout, int linecnt, string id, string token) {
    logPrint(linecnt, token, id);
    printToken(tokenout, token, id);
    if(symboltable.insert(id, token)) {
        symboltable.printAllScopeTable();
    }
}

void addString(ofstream &tokenout, int linecnt, string str, string token) {
    logPrint(linecnt, token, str, false);
    string str1 = "";
    for(int i = 0; i < str.length(); i++) {
        if(str[i] == '\\') {
            str1 += escapeCharMap[str[i+1]];
            i++;
        }
        else if(str[i]=='"'){}
        else {
            str1 += str[i];
        }
    }
    cout << " --> " << "<" << token << ", " << str1 << ">" << endl << endl;
    printToken(tokenout, token, str1);
}

void addComment(int start, string comment) {
    logPrint(start, "COMMENT", comment);
}

void ERROR(int line, string symbol, string errorMessege) {
    cout << "Error at line no " << line << ": " << errorMessege << " " << symbol << endl<<endl;
}
