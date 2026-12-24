// Small isometric path tracer. Rounded boxes, cylinders, spheres and two toy vehicles, soft sun, sky light,
// lamps, one bounce of diffuse light. Used by isoscene.py, which writes the scene file.
//   isoscene scene.txt out.bin W H spp cx cy scale id0 id1
// Output: float32 R, G, B (linear) and the share of the pixel covered by objects id0..id1.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <omp.h>
typedef struct{float x,y,z;} V;
static inline V v(float x,float y,float z){V a={x,y,z};return a;}
static inline V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);}
static inline V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static inline V mv(V a,V b){return v(a.x*b.x,a.y*b.y,a.z*b.z);}
static inline float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline V nrm(V a){return mul(a,1/sqrtf(dot(a,a)));}
static inline V cross(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
typedef struct{int type;V c,h;float r;float ca;int rot;V R0,R1,R2;int ax;V alb;V emi;float spec,op;int id;float stripe;V alb2;V lo,hi;} O; // 0 box 1 cylinder (axis ax) 2 sphere 3 car 4 van. R0..R2: rows, world to local
static O ob[4000];static int no=0;
static unsigned char*gnd;static int GW=0,GH=0;static float GX,GY,GP;static V GC;
static V hex(int h){float r=((h>>16)&255)/255.f,g=((h>>8)&255)/255.f,b=(h&255)/255.f;return v(powf(r,2.2),powf(g,2.2),powf(b,2.2));}
// ---- vehicles
static float smax(float a,float b,float k){float h=fmaxf(k-fabsf(a-b),0)/k;return fmaxf(a,b)+h*h*k*.25f;}
static float smin(float a,float b,float k){return -smax(-a,-b,k);}
static const float CAR[][2]={{-2.08,.34},{-2.16,.72},{-2.08,1.02},{-1.72,1.50},{-1.2,1.58},{-.15,1.56},{.32,1.44},{1.02,1.02},{1.80,.90},{2.10,.70},{2.12,.34}};
static const float VAN[][2]={{-2.60,.36},{-2.62,2.10},{-2.50,2.26},{.95,2.26},{1.32,2.12},{1.98,1.22},{2.48,1.06},{2.62,.80},{2.62,.36}};
static float poly(const float p[][2],int n,float y,float z){float d=1e9;int in=0;for(int i=0,j=n-1;i<n;j=i++){float ex=p[j][0]-p[i][0],ez=p[j][1]-p[i][1],wx=y-p[i][0],wz=z-p[i][1];float t=(wx*ex+wz*ez)/(ex*ex+ez*ez);t=t<0?0:t>1?1:t;float bx=wx-ex*t,bz=wz-ez*t;float q=bx*bx+bz*bz;if(q<d)d=q;if((p[i][1]>z)!=(p[j][1]>z)&&y<(p[j][0]-p[i][0])*(z-p[i][1])/(p[j][1]-p[i][1])+p[i][0])in=!in;}return in?-sqrtf(d):sqrtf(d);}
static float cylx(V p,float y,float z,float r,float x0,float hx){float a=sqrtf((p.y-y)*(p.y-y)+(p.z-z)*(p.z-z))-r;float b=fabsf(fabsf(p.x)-x0)-hx;return smax(a,b,.05f);}
static float vehd(int van,V p,int*m){ // front toward +y ; m: 0 body 1 glass 2 tyre 3 rim 4 head 5 tail 6 trim 7 dark
  float hw=van?.98f:.92f;float tz=van?1.15f:.95f;float w=hw-(p.z>tz?(p.z-tz)*(van?.07f:.26f):0);
  float ay=fabsf(p.y);w-=van?0:.10f*powf(ay/2.15f,4);if(van&&p.y>1.6f)w-=.10f*(p.y-1.6f);
  float R=.09f;float a=(van?poly(VAN,9,p.y,p.z):poly(CAR,11,p.y,p.z))+R;float b=(fabsf(p.x)-w)*.96f+R;
  float q=smax(a,b,.16f)-R; float wy0=van?-1.62f:-1.32f,wy1=van?1.72f:1.32f,wr=van?.37f:.345f;
  float arch=fminf(sqrtf((p.y-wy0)*(p.y-wy0)+(p.z-wr)*(p.z-wr)),sqrtf((p.y-wy1)*(p.y-wy1)+(p.z-wr)*(p.z-wr)))-(wr+.07f);
  if(fabsf(p.x)>hw-.38f)q=smax(q,-arch,.03f);
  int mm=0;float d=q;
  if(d<.03f){ float side=b-a; 
    if(!van){
      int gz=p.z>1.03f&&p.z<1.45f;
      if(side>0){ if(gz&&p.y>-1.62f&&p.y<1.0f-(p.z-1.0f)*1.6f&&!(p.y>-.42f&&p.y<-.34f)&&p.y>-1.62f+(p.z-1.0f)*.5f)mm=1; }
      else if(p.y>.33f&&p.y<1.0f&&p.z>1.04f&&fabsf(p.x)<w-.10f)mm=1; else if(p.y<-1.70f&&p.z>1.06f&&p.z<1.46f&&fabsf(p.x)<w-.12f)mm=1;
      if(p.y>1.86f&&p.z>.60f&&p.z<.80f&&fabsf(p.x)>.48f)mm=4; if(p.y<-2.0f&&p.z>.80f&&p.z<.97f)mm=5;
      if(p.z<.44f)mm=7; if(p.y>2.05f&&p.z<.60f&&p.z>.44f&&fabsf(p.x)<.62f)mm=7;
      if(side>0&&p.z>.50f&&p.z<.98f&&(fabsf(p.y-1.0f)<.010f||fabsf(p.y+.36f)<.010f||fabsf(p.y+1.0f)<.0f))mm=7;
    }else{
      if(side>0){ if(p.z>1.28f&&p.z<1.92f&&p.y>.62f&&p.y<1.93f-(p.z-1.22f)*.75f)mm=1; if(p.z>.95f&&p.z<1.12f&&p.y<.5f&&p.y>-2.45f)mm=6;
        if(p.z>.5f&&p.z<2.0f&&(fabsf(p.y-.50f)<.012f||fabsf(p.y+.95f)<.012f))mm=7;}
      else if(p.y>1.32f&&p.y<1.98f&&p.z>1.26f&&p.z<2.06f&&fabsf(p.x)<w-.09f)mm=1;
      else if(p.y<-2.5f&&p.z>1.3f&&p.z<1.95f&&fabsf(p.x)<.80f&&fabsf(p.x)>.05f)mm=1;
      if(p.y>2.42f&&p.z>.72f&&p.z<.94f&&fabsf(p.x)>.52f)mm=4; if(p.y<-2.5f&&p.z>.75f&&p.z<1.15f&&fabsf(p.x)>.78f)mm=5;
      if(p.z<.48f)mm=7;
    } }
  float t0=fminf(cylx(p,wy0,wr,wr,hw-.13f,.11f),cylx(p,wy1,wr,wr,hw-.13f,.11f));if(t0<d){d=t0;float rr=fminf(hypotf(p.y-wy0,p.z-wr),hypotf(p.y-wy1,p.z-wr));mm=rr<wr*.62f?3:2;}
  // mirrors
  {float my=van?1.42f:.72f,mz=van?1.30f:1.08f;V k=v(fabsf(p.x)-(hw+.10f),p.y-my,p.z-mz);float e=sqrtf(k.x*k.x*1.2f+k.y*k.y*2.f+k.z*k.z)-.11f;e*=.75f;if(e<d){d=e;mm=van?7:0;}}
  *m=mm;return d;}
// ---- BVH
typedef struct{V lo,hi;int l,r,i,n;}N;static N nd[9000];static int nn;static int ord[4000];
static int build(int a,int b){int k=nn++;V lo=v(1e9,1e9,1e9),hi=v(-1e9,-1e9,-1e9);for(int i=a;i<b;i++){O*o=&ob[ord[i]];lo=v(fminf(lo.x,o->lo.x),fminf(lo.y,o->lo.y),fminf(lo.z,o->lo.z));hi=v(fmaxf(hi.x,o->hi.x),fmaxf(hi.y,o->hi.y),fmaxf(hi.z,o->hi.z));}
 nd[k].lo=lo;nd[k].hi=hi;nd[k].i=a;nd[k].n=b-a;nd[k].l=-1;if(b-a>3){V e=sub(hi,lo);int ax=e.x>e.y?(e.x>e.z?0:2):(e.y>e.z?1:2);
  for(int i=a+1;i<b;i++)for(int j=i;j>a;j--){O*p=&ob[ord[j]],*q=&ob[ord[j-1]];float u=ax==0?p->lo.x+p->hi.x:ax==1?p->lo.y+p->hi.y:p->lo.z+p->hi.z,w=ax==0?q->lo.x+q->hi.x:ax==1?q->lo.y+q->hi.y:q->lo.z+q->hi.z;if(u<w){int t=ord[j];ord[j]=ord[j-1];ord[j-1]=t;}else break;}
  int m=(a+b)/2;int l=build(a,m);int r=build(m,b);nd[k].l=l;nd[k].r=r;}return k;}
typedef struct{float t;V n;V alb,emi;float spec,op;int id;}H;
static inline V toL(O*o,V p){return v(dot(o->R0,p),dot(o->R1,p),dot(o->R2,p));}
static inline V toW(O*o,V n){return v(o->R0.x*n.x+o->R1.x*n.y+o->R2.x*n.z,o->R0.y*n.x+o->R1.y*n.y+o->R2.y*n.z,o->R0.z*n.x+o->R1.z*n.y+o->R2.z*n.z);}
static inline int slab(V lo,V hi,V o,V id,float tm,float*t0){float a=(lo.x-o.x)*id.x,b=(hi.x-o.x)*id.x;float n=fminf(a,b),f=fmaxf(a,b);a=(lo.y-o.y)*id.y;b=(hi.y-o.y)*id.y;n=fmaxf(n,fminf(a,b));f=fminf(f,fmaxf(a,b));a=(lo.z-o.z)*id.z;b=(hi.z-o.z)*id.z;n=fmaxf(n,fminf(a,b));f=fminf(f,fmaxf(a,b));*t0=n;return f>=fmaxf(n,0)&&n<tm;}
static float rbox(V ro,V rd,V size,float rad){V m=v(1/rd.x,1/rd.y,1/rd.z);V n=mv(m,ro);V k=v(fabsf(m.x)*(size.x+rad),fabsf(m.y)*(size.y+rad),fabsf(m.z)*(size.z+rad));V t1=v(-n.x-k.x,-n.y-k.y,-n.z-k.z),t2=v(-n.x+k.x,-n.y+k.y,-n.z+k.z);float tN=fmaxf(fmaxf(t1.x,t1.y),t1.z),tF=fminf(fminf(t2.x,t2.y),t2.z);if(tN>tF||tF<0)return-1;float t=tN;
 V pos=add(ro,mul(rd,t));V s=v(pos.x<0?-1:1,pos.y<0?-1:1,pos.z<0?-1:1);ro=mv(ro,s);rd=mv(rd,s);pos=mv(pos,s);pos=sub(pos,size);pos=v(fmaxf(pos.x,pos.y),fmaxf(pos.y,pos.z),fmaxf(pos.z,pos.x));if(fminf(fminf(pos.x,pos.y),pos.z)<0)return t;
 V oc=sub(ro,size);V dd=mv(rd,rd),oo=mv(oc,oc),od=mv(oc,rd);float ra2=rad*rad;t=1e20f;{float b=od.x+od.y+od.z,c=oo.x+oo.y+oo.z-ra2,h=b*b-c;if(h>0)t=-b-sqrtf(h);}
 {float a=dd.y+dd.z,b=od.y+od.z,c=oo.y+oo.z-ra2,h=b*b-a*c;if(h>0){h=(-b-sqrtf(h))/a;if(h>0&&h<t&&fabsf(ro.x+rd.x*h)<size.x)t=h;}}
 {float a=dd.z+dd.x,b=od.z+od.x,c=oo.z+oo.x-ra2,h=b*b-a*c;if(h>0){h=(-b-sqrtf(h))/a;if(h>0&&h<t&&fabsf(ro.y+rd.y*h)<size.y)t=h;}}
 {float a=dd.x+dd.y,b=od.x+od.y,c=oo.x+oo.y-ra2,h=b*b-a*c;if(h>0){h=(-b-sqrtf(h))/a;if(h>0&&h<t&&fabsf(ro.z+rd.z*h)<size.z)t=h;}}
 return t>1e19f?-1:t;}
static void hitO(O*o,V ro,V rd,H*h,float t0,int any){
 if(o->type==0){float sh=t0>.05f?t0-.05f:0;ro=add(ro,mul(rd,sh));V p=sub(ro,o->c),d=rd;if(o->rot){p=toL(o,p);d=toL(o,d);}
  if(fabsf(d.x)<1e-6)d.x=1e-6;if(fabsf(d.y)<1e-6)d.y=1e-6;if(fabsf(d.z)<1e-6)d.z=1e-6;
  V in=v(o->h.x-o->r,o->h.y-o->r,o->h.z-o->r);float t=rbox(p,d,in,o->r);if(t>1e-4f&&(t+=sh)<h->t){h->t=t;if(any)return;V q=add(p,mul(d,t-sh));V e=v(fmaxf(fabsf(q.x)-in.x,0),fmaxf(fabsf(q.y)-in.y,0),fmaxf(fabsf(q.z)-in.z,0));V n=v(q.x<0?-e.x:e.x,q.y<0?-e.y:e.y,q.z<0?-e.z:e.z);if(o->r<.002f||dot(n,n)<1e-10f){float ax=fabsf(q.x)/o->h.x,ay=fabsf(q.y)/o->h.y,az=fabsf(q.z)/o->h.z;n=ax>ay&&ax>az?v(q.x,0,0):ay>az?v(0,q.y,0):v(0,0,q.z);}n=nrm(n);
   h->n=o->rot?toW(o,n):n;h->alb=o->alb;h->emi=o->emi;h->spec=o->spec;h->op=o->op;h->id=o->id;
   if(o->stripe>0){int k=(int)floorf((q.x+o->h.x)/o->stripe);if(k&1)h->alb=o->alb2;}}}
 else if(o->type==1){float od,dd,ox,oy,dx,dy;V p=sub(ro,o->c);if(o->rot){p=toL(o,p);rd=toL(o,rd);}if(o->ax==0){od=p.x;dd=rd.x;ox=p.y;oy=p.z;dx=rd.y;dy=rd.z;}else if(o->ax==1){od=p.y;dd=rd.y;ox=p.x;oy=p.z;dx=rd.x;dy=rd.z;}else{od=p.z;dd=rd.z;ox=p.x;oy=p.y;dx=rd.x;dy=rd.y;}
  float a=dx*dx+dy*dy,b=ox*dx+oy*dy,c=ox*ox+oy*oy-o->r*o->r;float best=h->t;int k=0;float D=b*b-a*c;if(a>1e-9f&&D>0){float t=(-b-sqrtf(D))/a;if(t>1e-4f&&t<best&&fabsf(od+dd*t)<=o->h.x){best=t;k=1;}}
  if(fabsf(dd)>1e-7f){float sg=dd>0?-1:1;float t=(sg*o->h.x-od)/dd;if(t>1e-4f&&t<best){float x=ox+dx*t,y=oy+dy*t;if(x*x+y*y<=o->r*o->r){best=t;k=2;}}}
  if(k){h->t=best;if(any)return;float x=ox+dx*best,y=oy+dy*best;if(k==1){x/=o->r;y/=o->r;h->n=o->ax==0?v(0,x,y):o->ax==1?v(x,0,y):v(x,y,0);}else{float s=dd>0?-1:1;h->n=o->ax==0?v(s,0,0):o->ax==1?v(0,s,0):v(0,0,s);}if(o->rot)h->n=toW(o,h->n);h->alb=o->alb;h->emi=o->emi;h->spec=o->spec;h->op=o->op;h->id=o->id;}}
 else if(o->type==2){V p=sub(ro,o->c);float b=dot(p,rd),c=dot(p,p)-o->r*o->r,D=b*b-c;if(D>0){float t=-b-sqrtf(D);if(t>1e-4f&&t<h->t){h->t=t;if(any)return;h->n=mul(add(p,mul(rd,t)),1/o->r);h->alb=o->alb;h->emi=o->emi;h->spec=o->spec;h->op=o->op;h->id=o->id;}}}
 else{int van=o->type==4;float D=o->ca;V p=sub(ro,o->c),d=rd;p.y*=D;p.x*=D;d.y*=D;d.x*=D;float t=fmaxf(t0,0);int m=0;for(int i=0;i<90;i++){V q=add(p,mul(d,t));if(t>h->t)return;if(q.z<-.02f||q.z>2.6f||fabsf(q.y)>2.9f||fabsf(q.x)>1.4f){if(i)return;}float e=vehd(van,q,&m);if(e<.0025f){if(t<.004f){t+=.01f;continue;}h->t=t;if(any)return;float g=.004f;int k;V n=v(vehd(van,v(q.x+g,q.y,q.z),&k)-vehd(van,v(q.x-g,q.y,q.z),&k),vehd(van,v(q.x,q.y+g,q.z),&k)-vehd(van,v(q.x,q.y-g,q.z),&k),vehd(van,v(q.x,q.y,q.z+g),&k)-vehd(van,v(q.x,q.y,q.z-g),&k));n=nrm(n);n.x*=D;n.y*=D;h->n=n;h->emi=v(0,0,0);h->spec=.5f;h->op=1;h->alb=o->alb;h->id=o->id;
    if(m==1){h->alb=hex(0x161D27);h->spec=1.f;}else if(m==2){h->alb=hex(0x1B1E23);h->spec=.05f;}else if(m==3){h->alb=hex(0xA9B2BD);h->spec=.4f;}else if(m==4){h->alb=hex(0xFFFFFF);h->emi=v(5.5,5.0,4.1);}else if(m==5){h->alb=hex(0xB01020);h->emi=v(1.5,.05,.06);}else if(m==6){h->alb=hex(0x2F6FDB);h->spec=.3f;}else if(m==7){h->alb=hex(0x20252C);h->spec=.1f;}return;}t+=e*.85f;}}
}
static void trace(V ro,V rd,H*h,int any){h->id=-1;V id=v(1/(fabsf(rd.x)<1e-8?1e-8:rd.x),1/(fabsf(rd.y)<1e-8?1e-8:rd.y),1/(fabsf(rd.z)<1e-8?1e-8:rd.z));
 if(rd.z<0){float t=-ro.z/rd.z;if(t>1e-4f&&t<h->t){h->t=t;if(any)return;V p=add(ro,mul(rd,t));h->n=v(0,0,1);h->emi=v(0,0,0);h->spec=0;h->id=0;h->op=1;if(!GW)h->alb=GC;else{float fx=(p.x-GX)*GP-.5f,fy=(p.y-GY)*GP-.5f;fx=fx<0?0:fx>GW-2?GW-2:fx;fy=fy<0?0:fy>GH-2?GH-2:fy;int ix=fx,iy=fy;float ux=fx-ix,uy=fy-iy;float c[3];for(int k=0;k<3;k++){unsigned char*g=gnd+(iy*GW+ix)*3+k;c[k]=((g[0]*(1-ux)+g[3]*ux)*(1-uy)+(g[GW*3]*(1-ux)+g[GW*3+3]*ux)*uy)/255.f;c[k]=powf(c[k],2.2f);}h->alb=v(c[0],c[1],c[2]);}}}
 int st[64],sp=0;st[sp++]=0;while(sp){N*k=&nd[st[--sp]];float t0;if(!slab(k->lo,k->hi,ro,id,h->t,&t0))continue;if(k->l<0){for(int i=0;i<k->n;i++){O*o=&ob[ord[k->i+i]];if(any?(o->op<1&&o->op>=0):o->op<0)continue; /* alpha < 1: no shadow, alpha < 0: shadow only */if(slab(o->lo,o->hi,ro,id,h->t,&t0)){float b=h->t;hitO(o,ro,rd,h,t0,any);if(any&&h->t<b)return;}}}else{st[sp++]=k->l;st[sp++]=k->r;}}}
static inline float rnd(unsigned*s){*s^=*s<<13;*s^=*s>>17;*s^=*s<<5;return(*s>>8)*(1.f/16777216.f);}
static V SUN,SUNC;static float SKY=1;static V sky(V d){float t=fmaxf(d.z,0);V a=v(.50,.58,.80),b=v(.20,.30,.58);V c=add(mul(a,1-t),mul(b,t));float g=fmaxf(0,dot(d,nrm(v(-.5,-.8,.25))));c=add(c,mul(v(1.0,.62,.38),powf(g,5)*.55f));return mul(c,.95f*SKY);}
static V LP[32],LC[32];static int nl=0;
static V cosh_(V n,unsigned*s){float a=6.2831853f*rnd(s),z=2*rnd(s)-1,r=sqrtf(fmaxf(0,1-z*z));return nrm(add(mul(n,1.0001f),v(r*cosf(a),r*sinf(a),z)));}
static V direct(V p,V n,unsigned*s){V c=v(0,0,0);V d=nrm(add(SUN,mul(v(rnd(s)-.5f,rnd(s)-.5f,rnd(s)-.5f),.13f)));float k=dot(n,d);if(k>0){H q;q.t=60;trace(p,d,&q,1);if(q.t>=60)c=mul(SUNC,k);}
 if(nl){int i=rnd(s)*nl;if(i>=nl)i=nl-1;V L=add(LP[i],mul(v(rnd(s)-.5f,rnd(s)-.5f,rnd(s)-.5f),.35f));V e=sub(L,p);float r2=dot(e,e),r=sqrtf(r2);e=mul(e,1/r);k=dot(n,e);if(k>0&&r<9){H q;q.t=r-.45f;trace(p,e,&q,1);if(q.t>=r-.45f)c=add(c,mul(LC[i],nl*k/(r2+.4f)));}}return c;}
static V shade(V ro,V rd,int depth,unsigned*s,int*id){H h;for(int g=0;;g++){h.t=1e9;trace(ro,rd,&h,0);if(h.id<0||h.op>=1||g>12||rnd(s)<h.op)break;ro=add(ro,mul(rd,h.t+.002f));}if(id)*id=h.id;if(h.id<0)return depth?sky(rd):v(0,0,0);V p=add(add(ro,mul(rd,h.t)),mul(h.n,.004f));V c=h.emi;if(depth>=3)return add(c,mv(h.alb,v(.25,.3,.4)));
 V dl=direct(p,h.n,s);V bd=cosh_(h.n,s);V in=shade(p,bd,depth+2,s,0);c=add(c,mv(h.alb,add(dl,in)));
 if(h.spec>0&&depth==0){float ct=-dot(rd,h.n);float F=(.04f+.96f*powf(1-fmaxf(ct,0),5))*h.spec;V rf=nrm(add(sub(rd,mul(h.n,2*dot(rd,h.n))),mul(v(rnd(s)-.5f,rnd(s)-.5f,rnd(s)-.5f),.06f)));V r=shade(p,rf,3,s,0);float sp=powf(fmaxf(0,dot(rf,SUN)),180)*2.f;c=add(c,mul(add(r,mul(SUNC,sp)),F*1.6f));}
 return c;}
static void bounds(O*o){V e=o->h;if(o->type==1){e=v(o->r,o->r,o->r);if(o->ax==0)e.x=o->h.x;if(o->ax==1)e.y=o->h.x;if(o->ax==2)e.z=o->h.x;}
 if(o->type==2)e=v(o->r,o->r,o->r);if(o->rot){V a=o->R0,b=o->R1,c=o->R2;e=v(fabsf(a.x)*e.x+fabsf(b.x)*e.y+fabsf(c.x)*e.z,fabsf(a.y)*e.x+fabsf(b.y)*e.y+fabsf(c.y)*e.z,fabsf(a.z)*e.x+fabsf(b.z)*e.y+fabsf(c.z)*e.z);}
 if(o->type>=3){float L=o->type==4?2.75:2.3;o->lo=v(o->c.x-1.25,o->c.y-L,0);o->hi=v(o->c.x+1.25,o->c.y+L,o->type==4?2.4:1.7);return;}
 e=add(e,v(.001,.001,.001));o->lo=sub(o->c,e);o->hi=add(o->c,e);}
static int scene(const char*fn){FILE*f=fopen(fn,"r");if(!f)return 1;char w[32];while(fscanf(f,"%31s",w)==1){
  if(!strcmp(w,"sun")){V d;if(fscanf(f,"%f%f%f%f%f%f",&d.x,&d.y,&d.z,&SUNC.x,&SUNC.y,&SUNC.z)!=6)return 2;SUN=nrm(d);}
  else if(!strcmp(w,"sky")){if(fscanf(f,"%f",&SKY)!=1)return 2;}
  else if(!strcmp(w,"lamp")){if(nl>=32||fscanf(f,"%f%f%f%f%f%f",&LP[nl].x,&LP[nl].y,&LP[nl].z,&LC[nl].x,&LC[nl].y,&LC[nl].z)!=6)return 2;nl++;}
  else if(!strcmp(w,"floor")){int c;if(fscanf(f,"%x",&c)!=1)return 2;GC=hex(c);}
  else if(!strcmp(w,"ground")){char p[512];if(fscanf(f,"%511s%d%d%f%f%f",p,&GW,&GH,&GX,&GY,&GP)!=6)return 2;gnd=malloc((size_t)GW*GH*3);FILE*g=fopen(p,"rb");if(!g||fread(gnd,1,(size_t)GW*GH*3,g)!=(size_t)GW*GH*3)return 3;fclose(g);}
  else if(!strcmp(w,"obj")){if(no>=4000)return 4;O*o=&ob[no++];int c,c2;V a,b;float ang;o->ca=1;
    if(fscanf(f,"%d%d%f%f%f%f%f%f%f%d%x%x%f%f%f%f%f%f%f",&o->type,&o->id,&o->c.x,&o->c.y,&o->c.z,&o->h.x,&o->h.y,&o->h.z,&o->r,&o->ax,&c,&c2,&o->stripe,&o->spec,&o->op,&o->emi.x,&o->emi.y,&o->emi.z,&ang)!=19)return 2;
    o->alb=hex(c);o->alb2=hex(c2);if(o->type>=3)o->ca=o->ax;if(fscanf(f,"%f%f%f",&a.x,&a.y,&a.z)!=3)return 2;(void)b;
    if(ang!=0){o->rot=1;a=nrm(a);float C=cosf(ang),S=sinf(ang),t=1-C;V m0=v(t*a.x*a.x+C,t*a.x*a.y-S*a.z,t*a.x*a.z+S*a.y),m1=v(t*a.x*a.y+S*a.z,t*a.y*a.y+C,t*a.y*a.z-S*a.x),m2=v(t*a.x*a.z-S*a.y,t*a.y*a.z+S*a.x,t*a.z*a.z+C);o->R0=v(m0.x,m1.x,m2.x);o->R1=v(m0.y,m1.y,m2.y);o->R2=v(m0.z,m1.z,m2.z);}
    bounds(o);}
  else return 5;}fclose(f);return 0;}
int main(int c,char**a){if(c<11){fprintf(stderr,"isoscene scene.txt out.bin W H spp cx cy scale id0 id1\n");return 1;}
 SUN=nrm(v(.55,-.62,.62));SUNC=v(2.05,1.62,1.20);GC=v(.2,.2,.2);int e=scene(a[1]);if(e){fprintf(stderr,"scene file: error %d\n",e);return 1;}
 int W=atoi(a[3]),HH=atoi(a[4]),spp=atoi(a[5]);float cx=atof(a[6]),cy=atof(a[7]),sc=atof(a[8]);int i0=atoi(a[9]),i1=atoi(a[10]);
 for(int i=0;i<no;i++)ord[i]=i;if(no)build(0,no);else{nd[0].l=-1;nd[0].n=0;}
 float el=30*M_PI/180;V fw=v(-cosf(el)*M_SQRT1_2,-cosf(el)*M_SQRT1_2,-sinf(el));V rt=v(-M_SQRT1_2,M_SQRT1_2,0);V up=cross(rt,fw);
 float*out=malloc(sizeof(float)*4*W*HH);
 #pragma omp parallel for schedule(dynamic,8)
 for(int y=0;y<HH;y++)for(int x=0;x<W;x++){V s=v(0,0,0);float cov=0;for(int k=0;k<spp;k++){unsigned sd=(unsigned)(x*73856093u)^(unsigned)(y*19349663u)^(unsigned)(k*83492791u);sd=sd*1664525u+1013904223u;if(!sd)sd=1;rnd(&sd);rnd(&sd);float px=(x+rnd(&sd)-cx)/sc,py=-(y+rnd(&sd)-cy)/sc;V ro=add(add(mul(rt,px),mul(up,py)),mul(fw,-60));int id;V q=shade(ro,fw,0,&sd,&id);float m=fmaxf(q.x,fmaxf(q.y,q.z));if(m>6)q=mul(q,6/m);s=add(s,q);if(id>=i0&&id<=i1)cov+=1;}
  float*o=out+(y*W+x)*4;o[0]=s.x/spp;o[1]=s.y/spp;o[2]=s.z/spp;o[3]=cov/spp;}
 FILE*f=fopen(a[2],"wb");if(!f)return 1;fwrite(out,4,(size_t)4*W*HH,f);fclose(f);return 0;}
