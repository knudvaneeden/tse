/* Experimental portable decoder based on supplied SemWare format and DLL.
   Copyright 1993 SemWare Corp. (original dictionary and algorithms).
   New implementation: reconstructed scoring; compatibility limited to tested corpus. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "spellcore.h"
static char **words, **sorted;
static unsigned long count, capacity;
static char suggestions[10][36];
static int scores[10];
static char eof_candidate[33], eof_prefix[3];
static int eof_plural;
static unsigned long u32(const unsigned char *p) {
 return (unsigned long)p[0] | ((unsigned long)p[1]<<8) | ((unsigned long)p[2]<<16) | ((unsigned long)p[3]<<24);
}
void spell_close(void) { unsigned long i; for(i=0;i<count;i++) free(words[i]); free(words); free(sorted); sorted=NULL; words=NULL; count=capacity=0; }
unsigned long spell_count(void) { return count; }
static int add(const char *s) { char **p; char *w; if(count==capacity) { unsigned long c=capacity?capacity*2:4096; p=(char**)realloc(words,c*sizeof(*words)); if(!p)return 0; words=p;capacity=c; } w=(char*)malloc(strlen(s)+1); if(!w)return 0; strcpy(w,s);words[count++]=w;return 1; }
static int cmp(const void *a,const void *b) { return strcmp(*(const char *const*)a,*(const char *const*)b); }
static int key(int c) { if(c<39)return c; if(c>=40&&c<=96)return c-1; if(c>=123&&c<=127)return c-27; if(c>=166)return c-65; return 255; }
int spell_open(const char *path) {
 FILE *f; unsigned char *b=NULL; long size; unsigned long p,end; int j,k,h,cp,n,flags,e,m,t,i,len; char root[33],w[33];
 static const char *suffix[]={"ing","ed","ly","ness","d","s"};
 spell_close(); eof_candidate[0]=eof_prefix[0]=0; eof_plural=0; f=fopen(path,"rb"); if(!f)return 0;
 if(fseek(f,0,SEEK_END)|| (size=ftell(f))<3234 || size>10000000L || fseek(f,0,SEEK_SET))goto fail;
 b=(unsigned char*)malloc(size); if(!b||fread(b,1,size,f)!=(size_t)size)goto fail;
 if(memcmp(b,"930817Copyright 1993 by SemWare Corp.  All rights reserved world wide.",70))goto fail;
 for(j=0;j<676;j++) { p=u32(b+70+4*j); if(!p)continue; end=size; for(k=j+1;k<676;k++)if(u32(b+70+4*k)){end=u32(b+70+4*k);break;} if(p<3234||end>(unsigned long)size||p>=end)goto fail; root[0]=0;
 /* Original final-section reader returns its stale first byte on a zero-byte
    refill, then EOF (-1). Its key table has a zero byte immediately before
    the table, so EOF tokens decode as the first triple. Emulate only the
    bounded zero-prefix, single-exception case, without out-of-bounds reads. */
 if(end==(unsigned long)size && end-p>=4 && end-p<=4096 && (b[p]&63)==3) {
   int z=(b[p]>>6), q;
   for(q=0;q<z;q++)memcpy(eof_candidate+3*q,b+2774,3);
   eof_candidate[3*z]=0; eof_prefix[0]=(char)('a'+j/26);
   eof_prefix[1]=(char)('a'+j%26); eof_prefix[2]=0; eof_plural=1;
 }
 while(p<end) { h=b[p++];if(!h){if(end==(unsigned long)size)eof_candidate[0]=0;break;} cp=(h>>2)&15;n=h>>6;flags=(h&2)?32:0;
 if(h&1){if(p>=end)goto fail;e=b[p++];m=(e&7)?1:e>>3; if(!(e&7)&&!m)goto fail; for(i=0;i<m;i++){if(!(e&7)||i){if(p>=end)goto fail;e=b[p++];} t=e>>3;switch(e&7){case 1:cp+=t;break;case 2:n+=t;break;case 3:flags+=t;break;default:goto fail;}}}
 if(cp>(int)strlen(root)||p+n>end||flags>63)goto fail;len=cp;
 for(i=0;i<n;i++){e=b[p++];k=key(e);t=k<78?3:k<191?2:1;if(len+t>32)goto fail;if(t==3)memcpy(root+len,b+2774+3*k,3);else if(t==2)memcpy(root+len,b+3008+2*(k-78),2);else root[len]=(char)e;len+=t;}
 root[len]=0;if(len<2||root[0]!='a'+j/26||root[1]!='a'+j%26||!add(root))goto fail;
 for(t=0;t<6;t++)if(flags&(1<<(i=(t+5)%6))){if(len+strlen(suffix[i])>32)goto fail;strcpy(w,root);strcat(w,suffix[i]);if(!add(w))goto fail;}
 }}
 sorted=(char**)malloc(count*sizeof(*sorted));if(!sorted)goto fail;memcpy(sorted,words,count*sizeof(*sorted));qsort(sorted,count,sizeof(*sorted),cmp);free(b);fclose(f);return count!=0;
 fail: free(b);fclose(f);spell_close();return 0;
}
static int normalize(const char *s,char *w){int n=0;while(*s=='\'')s++;while(*s&&n<32)w[n++]=(char)tolower((unsigned char)*s++);if(*s)return 0;while(n&&w[n-1]=='\'')n--;w[n]=0;return n;}
static int lookup(char *w){char *p=w;return count&&bsearch(&p,sorted,count,sizeof(*words),cmp)!=NULL;}
int spell_check(const char *s){char w[33];int n=normalize(s,w);if(!n)return 0;if(lookup(w)||!strcmp(w,"a")||!strcmp(w,"i"))return 1;if(n>2&&w[n-2]=='\''&&w[n-1]=='s'){if(w[n-3]=='s')return 0;w[n-2]=0;return lookup(w);}return 0;}
/* Reconstructed from original PE32 scoring routine RVA 0x1320. */
static int similar(int a,int b){
 const char *set="";
 switch(a){case 'a':set="eo";break;case 'e':set="aiouy";break;case 'i':set="aeoy";break;case 'o':set="aeu";break;case 'u':set="ao";break;case 'y':set="ei";break;case 's':set="z";break;case 'z':set="s";break;}
 return b!=0 && strchr(set,b)!=NULL;
}
static int compute_score(const char *w,const char *v){
 int l1=(int)strlen(w),l2=(int)strlen(v),score=abs(l1-l2),matches=0,run=1;
 int pre=0,suf=0,i,j,k,b=0,best,pos=0,last=1,copy=1,n,m;
 char x[33],y[33],*a=x,*z=y,*tmp;
 if(score>3)return 0;
 while(pre<l1&&pre<l2){
 if(w[pre]==v[pre]){matches+=run+4;run=1;}
 else if(similar(w[pre],v[pre])){matches++;run=0;}
 else {if(l1-pre==1&&l2-pre==1)return matches+3-score*score;break;}
 pre++;}
 if(pre==l1||pre==l2)return matches+5-score*score;
 run=1;
 while(suf<l1-pre&&suf<l2-pre){
 if(w[l1-1-suf]==v[l2-1-suf]){matches+=run+4;run=1;}
 else if(similar(w[l1-1-suf],v[l2-1-suf])){matches++;run=0;}
 else break;
 suf++;}
 if(suf==l1-pre||suf==l2-pre)return matches+5-score*score;
 suf=0;while(suf<l1&&suf<l2&&w[l1-1-suf]==v[l2-1-suf])suf++;
 n=l1-suf;m=l2-suf;i=0;while(i<n&&i<m&&w[i]==v[i])i++;
 n-=i;m-=i;memcpy(x,w+i,n);x[n]=0;memcpy(y,v+i,m);y[m]=0;
 if(n==1&&m==1)return matches-score*score;
 if(n>m){tmp=a;a=z;z=tmp;k=n;n=m;m=k;}
 while(b<m){best=0;for(j=0;j<n;j++){for(k=0;j+k<n&&b+k<m&&a[j+k]==z[b+k];k++);if(k>best){best=k;pos=j;}}
 if(best){b+=best;if(copy&&last-pos==1)score--;else if(best==1&&pos!=0&&!(b==m&&pos+1==n))score++;copy=1;last=pos;for(k=0;k<best;k++)a[pos+k]=' ';}
 else{b++;copy=0;score++;}}
 return matches-score+(score==0);
}
int spell_suggest(const char *s){char w[33],t;unsigned long i;int j,k,n,score,total=0,upper=0,lower=0,poss=0,pass=0; char candidate[36];memset(suggestions,0,sizeof(suggestions));for(j=0;j<10;j++)scores[j]=0;n=normalize(s,w);if(n>2&&w[n-2]==39&&w[n-1]=='s'){w[n-=2]=0;poss=1;}if(n<2)return 0;
 again:
 for(i=0;i<count;i++)if(!strncmp(w,words[i],2))break;
 if(i==count&&n>2){t=w[1];w[1]=w[2];w[2]=t;for(i=0;i<count;i++)if(!strncmp(w,words[i],2))break;}
 if(i==count)return 0;
 for(i=0;i<count;i++){if(strncmp(w,words[i],2))continue;score=compute_score(w,words[i]);if(score<=scores[9])continue;strcpy(candidate,words[i]);if(poss)strcat(candidate,candidate[strlen(candidate)-1]=='s'?"'":"'s");for(j=0;j<10;j++){if(!strcmp(suggestions[j],candidate))break;if(score>scores[j]){for(k=9;k>j;k--){scores[k]=scores[k-1];strcpy(suggestions[k],suggestions[k-1]);}scores[j]=score;strcpy(suggestions[j],candidate);break;}}}
 /* EOF artifact is a suggestion only, never a dictionary entry. */
 if(eof_candidate[0]&&!strncmp(w,eof_prefix,2)){
 for(k=0;k<=eof_plural;k++){int pos,shift;
 strcpy(candidate,eof_candidate);if(k)strcat(candidate,"s");
 score=compute_score(w,candidate);if(score<=scores[9])continue;
 if(poss)strcat(candidate,candidate[strlen(candidate)-1]=='s'?"'":"'s");
 for(pos=0;pos<10;pos++){if(!strcmp(suggestions[pos],candidate))break;
 if(score>scores[pos]){for(shift=9;shift>pos;shift--){scores[shift]=scores[shift-1];strcpy(suggestions[shift],suggestions[shift-1]);}scores[pos]=score;strcpy(suggestions[pos],candidate);break;}}
 }}
 if(!pass++){switch(w[0]){case 's':w[0]='c';goto again;case 'c':w[0]='s';goto again;case 'e':w[0]='i';goto again;case 'i':w[0]='e';goto again;}switch(w[1]){case 's':w[1]='c';goto again;case 'c':w[1]='s';goto again;case 'e':w[1]='u';goto again;case 'u':w[1]='e';goto again;}}

 for(i=0;s[i];i++){if(isupper((unsigned char)s[i]))upper=1;if(islower((unsigned char)s[i]))lower=1;}for(j=0;j<10&&suggestions[j][0];j++){if(upper&&!lower){for(k=0;suggestions[j][k];k++)suggestions[j][k]=(char)toupper((unsigned char)suggestions[j][k]);}else if(isupper((unsigned char)s[0]))suggestions[j][0]=(char)toupper((unsigned char)suggestions[j][0]);total++;}return total;}
const char *spell_get(int n){return n>=1&&n<=10?suggestions[n-1]:"";}

const char *spell_entry(unsigned long i){return i<count?words[i]:NULL;}
