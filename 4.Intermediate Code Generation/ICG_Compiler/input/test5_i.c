int f(int a){
	int k;
	k = 5;
	while(k>0){
		a++;
		k--;
	}
    k=3*a - 7;
	return k;
}

int g(int a, int b){
	
    int x,i;
    x=f(a);
	x=x+a+b;
    
    for(i=0;i<7;i++){
    	if(i%3 == 0){
    		x = x+5;
    	}
    	else{
    		x = x-1;
    	}
    }
    
    return x;
}

int main(){
    int a,b,i;
    a=1;
    b=2;
    a=g(a,b);
    println(a);
    for(i=0;i<4;i++){
        a=3;
        while(a>0){
            b++;
            a--;
        }
    }
    println(a);
    println(b);
    println( i);
    return 0;
}
