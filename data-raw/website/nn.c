// Convolution kernels for lepiVisionR in the browser. Layout: pixel by pixel, channels contiguous (float32).
#include <wasm_simd128.h>
#define wasm_f32x4_relaxed_madd(a,b,c) wasm_f32x4_add(wasm_f32x4_mul(a,b),c)
#define E(n) __attribute__((export_name(#n)))
static inline v128_t act6(v128_t v,int a){return a?wasm_f32x4_pmin(wasm_f32x4_pmax(v,wasm_f32x4_splat(0)),wasm_f32x4_splat(6)):v;}
// w: blocks of 8 outputs, each block ci x 8; b: bias padded to a multiple of 8
E(pw) void pw(const float*x,int n,int ci,int co,const float*w,const float*b,float*y,int a){
  for(int p=0;p<n;p+=2){int two=p+1<n;const float*x0=x+(long)p*ci,*x1=two?x0+ci:x0;float*y0=y+(long)p*co;
    for(int o=0;o<co;o+=8){const float*k=w+(long)o*ci;v128_t a0=wasm_v128_load(b+o),a1=wasm_v128_load(b+o+4),b0=a0,b1=a1;
      for(int i=0;i<ci;i++,k+=8){v128_t k0=wasm_v128_load(k),k1=wasm_v128_load(k+4),s=wasm_v128_load32_splat(x0+i),t=wasm_v128_load32_splat(x1+i);
        a0=wasm_f32x4_relaxed_madd(s,k0,a0);a1=wasm_f32x4_relaxed_madd(s,k1,a1);b0=wasm_f32x4_relaxed_madd(t,k0,b0);b1=wasm_f32x4_relaxed_madd(t,k1,b1);}
      a0=act6(a0,a);a1=act6(a1,a);b0=act6(b0,a);b1=act6(b1,a);
      if(o+8<=co){wasm_v128_store(y0+o,a0);wasm_v128_store(y0+o+4,a1);if(two){wasm_v128_store(y0+co+o,b0);wasm_v128_store(y0+co+o+4,b1);}}
      else{float t[16];wasm_v128_store(t,a0);wasm_v128_store(t+4,a1);wasm_v128_store(t+8,b0);wasm_v128_store(t+12,b1);for(int q=0;q<co-o;q++){y0[o+q]=t[q];if(two)y0[co+o+q]=t[8+q];}}
    }}}
// 3x3 depthwise, zero padding 1; w: 9 x c; c multiple of 4 (all layers are multiples of 8)
E(dw) void dw(const float*x,int W,int H,int c,int s,const float*w,const float*b,float*y){
  int ow=(W+s-1)/s,oh=(H+s-1)/s;
  for(int j=0;j<oh;j++)for(int i=0;i<ow;i++){int cx=i*s,cy=j*s;const float*t[9];const float*k[9];int n=0;
      for(int v=-1;v<2;v++)for(int u=-1;u<2;u++){int X=cx+u,Y=cy+v;if(X<0||Y<0||X>=W||Y>=H)continue;t[n]=x+((long)Y*W+X)*c;k[n++]=w+((v+1)*3+u+1)*c;}
      float*o=y+((long)j*ow+i)*c;
      for(int q=0;q<c;q+=4){v128_t a=wasm_v128_load(b+q);for(int m=0;m<n;m++)a=wasm_f32x4_relaxed_madd(wasm_v128_load(t[m]+q),wasm_v128_load(k[m]+q),a);wasm_v128_store(o+q,act6(a,1));}}}
E(stem) void stem(const float*x,int W,int H,int co,const float*w,const float*b,float*y,float*tmp){ // x: 3 channels; gathers 27 values, then a product
  int ow=W/2,oh=H/2;
  for(int j=0;j<oh;j++){float*g=tmp;for(int i=0;i<ow;i++)for(int c=0;c<3;c++)for(int v=-1;v<2;v++)for(int u=-1;u<2;u++){int X=2*i+u,Y=2*j+v;*g++=(X<0||Y<0||X>=W||Y>=H)?0:x[((long)Y*W+X)*3+c];}
    pw(tmp,ow,27,co,w,b,y+(long)j*ow*co,1);}}
E(add) void add(float*x,const float*y,int n){for(int i=0;i<n;i+=4)wasm_v128_store(x+i,wasm_f32x4_add(wasm_v128_load(x+i),wasm_v128_load(y+i)));}
E(addup) void addup(float*x,int W,int H,int c,const float*s){int w=W/2;for(int j=0;j<H;j++)for(int i=0;i<W;i++){float*a=x+((long)j*W+i)*c;const float*b=s+((long)(j/2)*w+i/2)*c;for(int q=0;q<c;q+=4)wasm_v128_store(a+q,wasm_f32x4_add(wasm_v128_load(a+q),wasm_v128_load(b+q)));}}
