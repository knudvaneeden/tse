/* UNICODEEDITTSE 1.0.0.0.78 - Romanian thread-local pre-translation bridge.
 * Separate binary: the tested Japanese/Korean/Chinese/Hindi DLL is untouched.
 * Only capture U+0218..U+021B in the focused Romanian editor, not literal '?'. */
typedef unsigned int U;
typedef unsigned long D;
typedef long L;
typedef void *H;
typedef unsigned short W;
#define WINAPI __stdcall
#define API __declspec(dllimport)
typedef struct { L left,top,right,bottom; } RECT;
typedef struct { D size,flags; H active,focus,capture,menu,move,caret; RECT rect; } GUIINFO;
typedef struct { H hwnd; U message,wParam; L lParam; D time; L x,y; } MSG;
typedef L (WINAPI *HOOKPROC)(int,U,L);
API H WINAPI SetWindowsHookExW(int,HOOKPROC,H,D);
API int WINAPI UnhookWindowsHookEx(H);
API L WINAPI CallNextHookEx(H,int,U,L);
API int WINAPI GetKeyboardState(unsigned char*);
API int WINAPI ToUnicodeEx(U,U,const unsigned char*,W*,int,U,H);
typedef L (WINAPI *SUBPROC)(H,U,U,L,U,U);
API D WINAPI GetCurrentThreadId(void);
API D WINAPI GetWindowThreadProcessId(H,D*);
API H WINAPI GetFocus(void);
API H WINAPI GetKeyboardLayout(D);
API int WINAPI GetGUIThreadInfo(D,GUIINFO*);
API int WINAPI SetWindowSubclass(H,SUBPROC,U,U);
API int WINAPI RemoveWindowSubclass(H,SUBPROC,U);
API L WINAPI DefSubclassProc(H,U,U,L);
#define CAPACITY 4096
#define ID 0x55453735u
static H target;
static int enabled;
static W queue[CAPACITY];
static U used,captures,failures,keycaptures;
static H messagehook;
static int active(H w) {
 GUIINFO g;
 g.size=sizeof(g);
 return enabled && target==w && GetFocus()==w &&
 ((U)GetKeyboardLayout(0)&0xffffu)==0x0418u &&
 GetGUIThreadInfo(GetCurrentThreadId(),&g) && !(g.flags&0x1eu);
}
static int append(W c,U n) {
 if(!n)n=1;
 if(n>=CAPACITY-used){++failures;return 0;}
 while(n--)queue[used++]=c;
 queue[used]=0;++captures;return 1;
}
/* WH_GETMESSAGE, current GUI thread only. PM_REMOVE ensures each key is
 * processed once. WM_NULL prevents TranslateMessage from generating '?'.
 * Flag 4 prevents ToUnicodeEx from altering dead-key state on Windows 10/11.
 * Never intercept Ctrl/Alt shortcuts (except AltGr), other layouts or keys. */
static L WINAPI getmessage(int code,U wp,L lp) {
 MSG *m=(MSG*)lp;
 unsigned char keys[256]; W out[8]; int n; U vk,scan;
 if(code>=0 && wp==1 && m && active(m->hwnd)) {
  if(m->message==0x100 || m->message==0x104) {
   vk=m->wParam;scan=((U)m->lParam>>16)&0xffu;
   if(vk<256 && vk!=0xe7 && GetKeyboardState(keys)) {
    if((!(keys[0x11]&0x80) && !(keys[0x12]&0x80)) || (keys[0xa5]&0x80)) {
     n=ToUnicodeEx(vk,scan,keys,out,8,4,GetKeyboardLayout(0));
     if(n==1 && out[0]>=0x218u && out[0]<=0x21bu && append(out[0],(U)m->lParam&0xffffu)) {
      ++keycaptures;m->message=0;m->wParam=0;m->lParam=0;
     }
    }
   }
  } else if((m->message==0x102 || m->message==0x109) && m->wParam>=0x218u && m->wParam<=0x21bu) {
   if(append((W)m->wParam,(U)m->lParam&0xffffu)){m->message=0;m->wParam=0;m->lParam=0;}
  }
 }
 return CallNextHookEx(messagehook,code,wp,lp);
}
static int unhook(void) {
 if(messagehook){if(!UnhookWindowsHookEx(messagehook))return 0;messagehook=0;}
 return 1;
}
static L WINAPI subclass(H w,U msg,U wp,L lp,U id,U data) {
 GUIINFO g;
 (void)id;(void)data;
 if(msg==0x82){enabled=0;unhook();target=0;used=0;RemoveWindowSubclass(w,subclass,ID);return DefSubclassProc(w,msg,wp,lp);}
 if(!enabled && target==w){if(RemoveWindowSubclass(w,subclass,ID)){target=0;used=0;}return DefSubclassProc(w,msg,wp,lp);}
 g.size=sizeof(g);
 if(enabled && target==w && GetFocus()==w && ((U)GetKeyboardLayout(0)&0xffffu)==0x0418u && GetGUIThreadInfo(GetCurrentThreadId(),&g) && !(g.flags&0x1eu)){
  if(msg==0x109 && wp==0xffffu) return 1;
  if((msg==0x102 || msg==0x109) && wp>=0x218u && wp<=0x21bu){
   U n=(U)lp&0xffffu; if(!n)n=1;
   if(n<CAPACITY-used){while(n--)queue[used++]=(W)wp;queue[used]=0;++captures;return 0;}
   ++failures;
  }
 }
 return DefSubclassProc(w,msg,wp,lp);
}
L WINAPI BridgeControl(H w,U op,U wp,L lp){
 U i;W *out;
 if(op<0x8001 || op>0x8007)return 0;op-=0x8000;
 if(op==2)enabled=0;
 if(op==2 && !target){used=0;return unhook();}
 if(!w || GetWindowThreadProcessId(w,0)!=GetCurrentThreadId())return -1;
 if(op==1){if(target==w){enabled=1;return 1;}if(target || GetFocus()!=w)return -2;if(!SetWindowSubclass(w,subclass,ID,0))return 0;target=w;enabled=1;used=captures=failures=keycaptures=0;messagehook=SetWindowsHookExW(3,getmessage,0,GetCurrentThreadId());if(!messagehook)++failures;return 1;}
 if(target!=w)return -2;
 switch(op){case 2:used=0;if(!unhook())return 0;if(!RemoveWindowSubclass(w,subclass,ID))return 0;target=0;return 1;
 case 3:if(!used)return 0;if(!lp || wp<=used)return -3;out=(W*)lp;for(i=0;i<=used;++i)out[i]=queue[i];return (L)used;
 case 4:if(wp>used)return 0;for(i=wp;i<used;++i)queue[i-wp]=queue[i];used-=wp;queue[used]=0;return 1;
 case 5:return wp==1?(L)captures:wp==2?(L)failures:wp==3?(L)keycaptures:(L)used;
 default:return 0;}
}
