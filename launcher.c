int _NSGetExecutablePath(char *buf, unsigned int *size);
int Py_BytesMain(int argc, char **argv);
int setenv(const char *name, const char *value, int overwrite);
static int slen(const char *s){int n=0;while(s[n])n++;return n;}
static void scpy(char *d,const char *s){while(*s)*d++=*s++;*d=0;}
static void scat(char *d,const char *s){scpy(d+slen(d),s);}
int main(int argc,char **argv){
 char exe[4096]; unsigned int n=sizeof(exe);
 if(_NSGetExecutablePath(exe,&n)) return 1;
 int i=slen(exe)-1; while(i>0 && exe[i]!='/') i--; exe[i]=0; /* .../Contents/MacOS */
 char res[4096]; scpy(res,exe); scat(res,"/../Resources");
 char buf[4096];
 scpy(buf,res); scat(buf,"/runtime/python3.15"); setenv("PYTHONHOME",buf,1);
 scpy(buf,res); scat(buf,"/site-packages"); setenv("PYTHONPATH",buf,1);
 setenv("PYTHONNOUSERSITE","1",1);
 scpy(buf,res); scat(buf,"/lib"); setenv("DYLD_FALLBACK_LIBRARY_PATH",buf,1);
 scpy(buf,res); scat(buf,"/bin:/usr/bin:/bin:/usr/sbin:/sbin"); setenv("PATH",buf,1);
 char py[4096]; scpy(py,exe); scat(py,"/Downer");
 char mainpy[4096]; scpy(mainpy,res); scat(mainpy,"/main.py");
 char *args[64]; int a=0;
 args[a++]=py; args[a++]="-s"; args[a++]=mainpy;
 for(int k=1;k<argc && a<63;k++) args[a++]=argv[k];
 args[a]=0;
 /* Embed Python in the original app process so LaunchServices keeps Downer identity. */
 return Py_BytesMain(a,args);
}
