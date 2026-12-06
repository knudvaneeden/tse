/* UNICODEEDITTSE 1.0.0.0.71 - experimental 32-bit Japanese/Korean/Chinese/Hindi IMM bridge.
 * No CRT, no clipboard access, no external process or global hooks.
 * Only subclass the editor's focused window on its owning GUI thread.
 * Build instructions: unicodeedittse_ime_build.md.
 */
typedef unsigned int U;
typedef unsigned long D;
typedef long L;
typedef void *H;
typedef unsigned short W;
#define WINAPI __stdcall
#define API __declspec(dllimport)
typedef struct { L x,y; } POINT;
typedef struct { L left,top,right,bottom; } RECT;
typedef struct { D style; POINT point; RECT area; } COMPOSITIONFORM;
typedef struct { D size,flags; H active,focus,capture,menu,move,caret; RECT rect; } GUIINFO;
typedef L (WINAPI *SUBPROC)(H,U,U,L,U,U);
API D WINAPI GetCurrentThreadId(void);
API D WINAPI GetWindowThreadProcessId(H,D*);
API H WINAPI GetFocus(void);
API H WINAPI GetKeyboardLayout(D);
API int WINAPI GetGUIThreadInfo(D,GUIINFO*);
API int WINAPI GetCaretPos(POINT*);
API int WINAPI SetWindowSubclass(H,SUBPROC,U,U);
API int WINAPI RemoveWindowSubclass(H,SUBPROC,U);
API L WINAPI DefSubclassProc(H,U,U,L);
API H WINAPI ImmGetContext(H);
API int WINAPI ImmReleaseContext(H,H);
API L WINAPI ImmGetCompositionStringW(H,D,void*,D);
API int WINAPI ImmSetCompositionWindow(H,COMPOSITIONFORM*);
#define CAPACITY 4096
#define ID 0x55453634u
static H target;
static volatile int enabled;
static W queue[CAPACITY];
static U used;
static U captures, failures, placements;
static POINT visual;
static int visual_valid;
static L WINAPI subclass(H,U,U,L,U,U);
static int eligible(H w) {
 GUIINFO g;
 U lang=(U)GetKeyboardLayout(0)&0xffffu;
 g.size=sizeof(g);
 return enabled && target==w && GetFocus()==w &&
   (lang==0x0411u || lang==0x0412u || lang==0x0439u || (lang&0x3ffu)==4u) &&
   GetGUIThreadInfo(GetCurrentThreadId(),&g) && !(g.flags&0x1eu);
}
static void position(H w) {
 H c; COMPOSITIONFORM f; GUIINFO g;
 g.size=sizeof(g);
 if ((((U)GetKeyboardLayout(0)&0x3ffu)==4u || ((U)GetKeyboardLayout(0)&0xffffu)==0x0439u) && visual_valid) {
   f.point=visual;
 } else {
   if (!GetGUIThreadInfo(GetCurrentThreadId(),&g) || g.caret!=w) return;
   if (!GetCaretPos(&f.point)) return;
   f.point.y=g.rect.bottom;
 }
 f.style=2; /* CFS_POINT: let the IME adjust near the caret */
 f.area.left=f.area.top=f.area.right=f.area.bottom=0;
 c=ImmGetContext(w);
 if (c) { if (ImmSetCompositionWindow(c,&f)) ++placements; ImmReleaseContext(w,c); }
}
static L WINAPI subclass(H w,U msg,U wp,L lp,U id,U data) {
 (void)id; (void)data;
 if (msg==0x82) { /* WM_NCDESTROY */
   enabled=0; target=0; used=0; RemoveWindowSubclass(w,subclass,ID);
   return DefSubclassProc(w,msg,wp,lp);
 }
 if (!enabled && target==w) {
   if (RemoveWindowSubclass(w,subclass,ID)) { target=0; used=0; }
   return DefSubclassProc(w,msg,wp,lp);
 }
 if (eligible(w)) {
   if (msg==0x10d) position(w); /* WM_IME_STARTCOMPOSITION */
   if (msg==0x10f && (lp&0x800)) { /* WM_IME_COMPOSITION / GCS_RESULTSTR */
     H c=ImmGetContext(w);
     if (c) {
       L n=ImmGetCompositionStringW(c,0x800,0,0);
       if (n>0 && !(n&1) && (U)n <= (CAPACITY-1-used)*2) {
         L actual=ImmGetCompositionStringW(c,0x800,queue+used,(D)n);
         ImmReleaseContext(w,c);
         if (actual==n) {
           used+=(U)n/2; queue[used]=0; ++captures;
           /* Do not forward the committed result to the ANSI default handler.
            * Forward a simultaneous new preedit, if present, with result bits cleared. */
           if (lp&0x1b8) return DefSubclassProc(w,msg,0,lp&0x1b8);
           return 0;
         }
       } else ImmReleaseContext(w,c);
     }
     ++failures; /* fail open: never silently swallow an uncaptured result */
   }
 }
 return DefSubclassProc(w,msg,wp,lp);
}
/* WNDPROC ABI, called synchronously by SAL via CallWindowProcA.
 * 1 attach, 2 detach, 3 snapshot UTF-16 (capacity in units), 4 acknowledge,
 * 5 counters (selector in wp), 6 reposition, 7 cache visual Chinese caret. No callbacks into SAL.
 * Only access on the editor GUI thread; SAL must not unload on detach failure.
 */
L WINAPI BridgeControl(H w,U op,U wp,L lp) {
 U i; W *out;
 if (op<0x8001 || op>0x8007) return 0;
 op-=0x8000;
 if (op==2) enabled=0;
 if (op==2 && !target) { enabled=0; used=0; return 1; }
 if (!w || GetWindowThreadProcessId(w,0)!=GetCurrentThreadId()) return -1;
 if (op==1) {
   if (target==w) { enabled=1; return 1; }
   if (target || GetFocus()!=w) return -2;
   if (!SetWindowSubclass(w,subclass,ID,0)) return 0;
   target=w; enabled=1; visual_valid=0; used=captures=failures=placements=0; position(w); return 1;
 }
 if (target!=w) return -2;
 switch(op) {
 case 2: enabled=0; used=0; if (!RemoveWindowSubclass(w,subclass,ID)) return 0; target=0; return 1;
 case 3: if (!used) return 0; if (!lp || wp<=used) return -3;
   out=(W*)lp; for(i=0;i<=used;++i) out[i]=queue[i]; return (L)used;
 case 4: if (wp>used) return 0; for(i=wp;i<used;++i) queue[i-wp]=queue[i]; used-=wp; queue[used]=0; return 1;
 case 5: return wp==1?(L)captures:wp==2?(L)failures:wp==3?(L)placements:(L)used;
 case 6: position(w); return 1;
 case 7: /* Chinese visual caret, client coordinates. Update cache, not active preedit. */
   if (wp>32767u || lp<0 || lp>32767) { visual_valid=0; return 0; }
   visual.x=(L)wp; visual.y=lp; visual_valid=1; return 1;
 }
 return 0;
}
