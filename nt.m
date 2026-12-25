#import<CoreData/CoreData.h>
#import<AppKit/AppKit.h>
#import<spawn.h>
#import<sys/file.h>
#define V(o,k) [o valueForKey:@#k]
#define W(o,k,v) [o setValue:v forKey:@#k]
#define K(c) NSClassFromString(@#c)
#define X(...) {fprintf(stderr,"nt: "__VA_ARGS__);exit(1);}
#define I(x) V(x,identifier)
#define Si(x) Sh(I(x),Al())
#define Is(c) else if([o isEqual:@#c])
#define Nw @[].mutableCopy
#define Ch(x) [x updateChangeCountWithReason:@"nt"];
#define Po [V(C,crossProcessChangeCoordinator)postAccountDidChangeNotification];
#define Lk(x) [V(x,isPasswordProtectedAndLocked)boolValue]
#define Ky @"n style done todo text"
#define Ap [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.Notes"].firstObject
#define Rl(t) [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:t]];
@interface NSObject(_)
+startSharedContextWithOptions:(long)o;+localAccountInContext:c;+newEmptyNoteInFolder:f;+newFolderInAccount:a;+newFolderInParentFolder:f;+deleteFolder:f;-postAccountDidChangeNotification;-regenerateTitle:(BOOL)a snippet:(BOOL)b;-updateChangeCountWithReason:r;-notifyAttachmentsNoteWillMoveToRecentlyDeletedFolder;-initWithIdentifier:i done:(BOOL)d;-todoWithDone:(BOOL)d;
@end
NSManagedObjectContext*M;NSRunningApplication*Na;int Dl;BOOL Fg;extern char**environ;id A,C,z,G,w,Ag,Td,Ex,Kc,Er,Cd,Qp,Nt=@"ICNote",Fd=@"ICFolder";BOOL J;int n;NSRange B[1<<20],R[1<<20];FILE*Fo;
id g(int i){if(i<[A count])return A[i];X("usage: nt [-j] [-e TEXT] CMD\n ls [FOLDER]\n cat|rm NOTE\n grep TEXT\n new FOLDER TITLE [LINE]...\n add NOTE LINE...\n set NOTE N LINE\n tick|untick NOTE N\n mv NOTE FOLDER\n mkdir NAME [PARENT]\n rmdir FOLDER\n sync\nNOTE, FOLDER, PARENT: id, id prefix or title\nN: line number or todo id prefix\nLINE: text, [ ] text or [x] text\n-e: change line N only if it reads TEXT\n")}
void P(id k,id r){if(J){id o=Nw;for(id x in r)[o addObject:[NSDictionary dictionaryWithObjects:x forKeys:[k componentsSeparatedByString:@" "]]];r=@[@[[[NSString alloc]initWithData:[NSJSONSerialization dataWithJSONObject:o options:0 error:0]encoding:4]]];}for(id x in r)fprintf(Fo?:stdout,"%s\n",[[x componentsJoinedByString:@"\t"]UTF8String]);}
void S(){int e=dup(2);dup2(open("/dev/null",1),2);if(![M save:0]){dup2(e,2);X("save failed\n")}}
id F(id e,id f,...){va_list v;va_start(v,f);id r=[NSFetchRequest fetchRequestWithEntityName:e];[r setPredicate:[NSPredicate predicateWithFormat:[@"markedForDeletion=0" stringByAppendingString:f]arguments:v]];return[M executeFetchRequest:r error:0];}
id Sh(id i,id a){if(J||![i length])return i;int l=8;for(id o in a)if(o!=NSNull.null&&![o isEqual:i])l=MAX(l,(int)[[i commonPrefixWithString:o options:1]length]+1);return l<[i length]?[i substringToIndex:l]:i;}
id Al(){return Ag=Ag?:[[[F(Nt,@"")arrayByAddingObjectsFromArray:F(Fd,@"")]arrayByAddingObjectsFromArray:F(@"ICAccount",@"")]valueForKey:@"identifier"];}
void Z(id i){P(@"id",@[@[Sh(i,Al())]]);}
id Gr(id x){return@[Si(x),V(x,title)?:@"",[x isKindOfClass:K(ICNote)]?V(V(x,folder),localizedTitle)?:z:V(V(x,account),localizedName)?:z];}
id O(id e,id s){id r=F(e,[@"&&(identifier BEGINSWITH[c]%@||title=%@&&" stringByAppendingString:e==Nt?@"folder.folderType!=1&&folder.markedForDeletion=0)":@"folderType!=1)"],[s length]>3?s:@"-",s),m=Nw;if([r count]-1){fprintf(stderr,"nt: %s %s %s\n",[r count]?"several":"no",[e UTF8String]+2,[s UTF8String]);for(id x in r)[m addObject:Gr(x)];Fo=stderr;P(@"id title in",m);exit(1);}return r[0];}
void k(id x,int w){if(Lk(x)||w&&[V(x,isSharedReadOnly)boolValue])X("note is locked or read-only\n")}
id y(int i){return[G attribute:@"TTStyle" atIndex:B[i].location effectiveRange:0];}
int T(id p){return p?[V(p,style)intValue]:3;}
void L(id x){G=V(V(x,mergeableString),attributedString);n=0;Td=Nw;[[G string]enumerateSubstringsInRange:NSMakeRange(0,[G length])options:513 usingBlock:^(id s,NSRange b,NSRange r,BOOL*t){B[n]=b;R[n]=r;id p=y(n++);[Td addObject:T(p)-103?@"":[V(V(p,todo),uuid)UUIDString]?:@""];}];}
id Rw(int i){id p=y(i),d=T(p)-103?0:V(p,todo);return@[@(i),@(T(p)),d?V(d,done):z,d?Sh(Td[i],Td):z,[[G string]substringWithRange:B[i]]];}
int j(id r){id m=Nw;for(int i=0;i<n;i++)if([r length]>3&&![Td[i] rangeOfString:r options:9].location||[[@(i)stringValue]isEqual:r])[m addObject:Rw(i)];if([m count]-1){fprintf(stderr,"nt: %s line %s\n",[m count]?"several":"no",[r UTF8String]);Fo=stderr;P(Ky,m);exit(1);}int i=[m[0][0]intValue];if(Ex&&![[[G string]substringWithRange:B[i]]isEqual:[Ex stringByReplacingOccurrencesOfString:@"\n"withString:@"\u2028"]]){P(Ky,m);X("line %d has changed\n",i)}return i;}
void Q(id x){k(x,0);L(x);id r=Nw;for(int i=0;i<n;i++)[r addObject:Rw(i)];P(Ky,r);}
id N(int s){id p=[K(ICTTParagraphStyle) new];W(p,uuid,NSUUID.UUID);W(p,style,@(s));return p;}
id Y(id t,id d,id p,id e){int c=[t hasPrefix:@"[ ] "]?1:[t hasPrefix:@"[x] "]?2:0;if(c){id o=T(p)-103?0:V(p,todo);W(p,todo,o?[o todoWithDone:c>1]:[[K(ICTTTodo) alloc]initWithIdentifier:NSUUID.UUID done:c>1]);W(p,style,@103);t=[t substringFromIndex:4];}d[@"TTStyle"]=p;return[[NSAttributedString alloc]initWithString:[[t stringByReplacingOccurrencesOfString:@"\n"withString:@"\u2028"]stringByAppendingString:e]attributes:d];}
void E(id x,void(^b)(id)){k(x,1);id s=V(x,mergeableString);[x beginEditing];[s beginEditing];L(x);b(s);[s endEditing];[x endEditing];V(x,saveNoteData);[x regenerateTitle:1 snippet:1];Ch(x)S();[Kc addObject:x];}
void H(id x,int f){E(x,^(id s){int l=[G length];id m=[NSMutableAttributedString new],d=l?[G attributesAtIndex:l-1 effectiveRange:0]:0,q=@{}.mutableCopy;q[@"ICTTFont"]=d[@"ICTTFont"];if(l&&[[G string]characterAtIndex:l-1]-10)[m appendAttributedString:[[NSAttributedString alloc]initWithString:@"\n"attributes:d]];for(int i=3,t=f;i<[A count];t=3)[m appendAttributedString:Y(A[i++],q,N(t),@"\n")];[s replaceCharactersInRange:NSMakeRange(l,0)withAttributedString:m];});}
void D(id x,id f){k(x,1);id a=V(V(x,folder),account);f=f?:V(a,trashFolder);if(!f||a!=V(f,account))X("folder is in another account\n")if([V(f,folderType)intValue]==1)[x notifyAttachmentsNoteWillMoveToRecentlyDeletedFolder];W(x,folder,f);W(x,folderModificationDate,NSDate.date);Ch(x)[Kc addObject:x];}
#define Ur(x) [[[x objectID]URIRepresentation]absoluteString]
id U(id x){NSDictionary*e=0;int r=[[[[NSAppleScript alloc]initWithSource:[NSString stringWithFormat:@"if application \"Notes\" is not running then return 2\ntell application \"Notes\"\nrepeat 40 times\ntry\nset n to note id \"%1$@\"\nset c to container of n\nif id of c is \"%2$@\" and plaintext of n is \"%3$@\" then exit repeat\nend try\ndelay 0.05\nend repeat\nset n to note id \"%1$@\"\nset c to container of n\nif id of c is not \"%2$@\" then return 1\nmove n to c\nend tell\nreturn 0",Ur(x),Ur(V(x,folder)),[[V(x,noteAsPlainText)stringByReplacingOccurrencesOfString:@"\\"withString:@"\\\\"]stringByReplacingOccurrencesOfString:@"\""withString:@"\\\""]]]executeAndReturnError:&e]int32Value];return e?[@"can't ask Notes.app to upload: " stringByAppendingString:e[NSAppleScriptErrorMessage]]:r>1?@"Notes.app isn't running":r?@"Notes.app hasn't seen the change":0;}
int Lo(id p,int f){int d=open([p UTF8String],O_RDWR|O_CREAT,0600);if(d>=0&&flock(d,f)){close(d);d=-1;}return d;}
NSMutableOrderedSet*Qr(){id s=[NSMutableOrderedSet orderedSetWithArray:[[NSString stringWithContentsOfFile:Qp encoding:4 error:0]?:@"" componentsSeparatedByString:@"\n"]];[s removeObject:@""];return s;}
NSMutableOrderedSet*Qa(id a,id r){int d=Lo(Qp,LOCK_EX);id s=Qr();[s addObjectsFromArray:a?:@[]];if(r)[s minusSet:r];[[[[s array]componentsJoinedByString:@"\n"]stringByAppendingString:@"\n"]writeToFile:Qp atomically:0 encoding:4 error:0];close(d);return s;}
void Lg(id i,id m){Er[i]=m;if(Fg)fprintf(stderr,"nt: %s: %s\n",[[i substringToIndex:8]UTF8String],[m UTF8String]);id p=[Cd stringByAppendingString:@"log"];NSData*d;NSRange r;FILE*f=fopen([p UTF8String],"a");fprintf(f,"%s\t%s\t%s\n",[[NSDate.date description]UTF8String],[i UTF8String],[m UTF8String]);fflush(f);if(ftell(f)>65536){d=[NSData dataWithContentsOfFile:p];d=[d subdataWithRange:NSMakeRange(d.length-32768,32768)];r=[d rangeOfData:[NSData dataWithBytes:"\n" length:1]options:0 range:NSMakeRange(0,32768)];[[d subdataWithRange:NSMakeRange(NSMaxRange(r),32768-NSMaxRange(r))]writeToFile:p atomically:1];}fclose(f);}
BOOL St(){NSDictionary*e;if(Ap)return 1;[[NSTask launchedTaskWithLaunchPath:@"/usr/bin/open" arguments:@[@"-gjb",@"com.apple.Notes"]]waitUntilExit];for(int i=0;i<40&&!(Na=Ap);i++)Rl(.25)for(int i=0;Na&&i<80;i++){e=0;if([[[NSAppleScript alloc]initWithSource:@"tell application \"Notes\" to count accounts"]executeAndReturnError:&e]||[e[NSAppleScriptErrorNumber]intValue]==-1743)break;Rl(.25)}return!!Na;}
void Qt(){NSRunningApplication*b=Ap;if(Na&&[b processIdentifier]==[Na processIdentifier]&&[b isHidden]&&![b isActive]){[b terminate];for(int i=0;i<40&&Ap;i++)Rl(.25)}Na=0;}
void Dr(){NSMutableOrderedSet*q;id f=[NSMutableSet set],t=@{}.mutableCopy,os,d,e,o;M.stalenessInterval=0;for(;;){q=Qa(0,0);[q minusSet:f];
if(![q count]){Qt();int l=Lo(Qp,LOCK_EX);q=Qr();[q minusSet:f];if(![q count]){flock(Dl,LOCK_UN);close(l);return;}close(l);continue;}
if(!St()){for(id i in q)Lg(i,@"can't start Notes.app");[f unionSet:[q set]];continue;}
os=Nw;for(id i in q){o=[F(Nt,@"&&identifier=%@",i)firstObject]?:[F(Fd,@"&&identifier=%@",i)firstObject];if(!o){Lg(i,@"no longer exists");Qa(0,[NSSet setWithObject:i]);continue;}t[i]=t[i]?:NSDate.date;if([o isKindOfClass:K(ICNote)]&&(e=U(o))){Lg(i,e);[f addObject:i];}else[os addObject:o];}
while([os count]){d=[NSMutableSet set];for(o in os){[M refreshObject:o mergeChanges:0];if(V(o,cloudState))[M refreshObject:V(o,cloudState)mergeChanges:0];if(![V(o,needsToBePushedToCloud)boolValue])[d addObject:I(o)];else if([t[I(o)]timeIntervalSinceNow]<-60){Lg(I(o),@"Notes.app didn't upload it within a minute");[f addObject:I(o)];}}
[os filterUsingPredicate:[NSPredicate predicateWithFormat:@"!(identifier IN %@)&&!(identifier IN %@)",d,f]];if(![[Qa(0,d)set]isSubsetOfSet:[q set]])break;if([os count])Rl(.5)}}}
void Sp(){posix_spawnattr_t a;posix_spawn_file_actions_t f;pid_t p;char*v[]={(char*)[NSBundle.mainBundle.executablePath UTF8String],"--drain",0};posix_spawnattr_init(&a);posix_spawnattr_setflags(&a,POSIX_SPAWN_SETSID);posix_spawn_file_actions_init(&f);for(int i=0;i<3;i++)posix_spawn_file_actions_addopen(&f,i,"/dev/null",O_RDWR,0);posix_spawn(&p,v[0],&f,&a,v,environ);}
int main(){A=NSProcessInfo.processInfo.arguments.mutableCopy;J=[A containsObject:@"-j"];[A removeObject:@"-j"];NSUInteger e=[A indexOfObject:@"-e"];if(e<[A count]){Ex=g(e+1);[A removeObjectsInRange:NSMakeRange(e,2)];}z=J?NSNull.null:@"";
if(!fopen([[@"~/Library/Group Containers/group.com.apple.notes/NoteStore.sqlite" stringByExpandingTildeInPath]UTF8String],"r"))X("can't read the Notes store: give this terminal Full Disk Access in System Settings > Privacy & Security\n")
[[NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/NotesShared.framework"]load];id o=K(ICNoteContext),x,f;[o startSharedContextWithOptions:0];C=V(o,sharedContext);M=V(C,managedObjectContext);w=Nw;Kc=Nw;Er=@{}.mutableCopy;Cd=[@"~/Library/Caches/nt/" stringByExpandingTildeInPath];[NSFileManager.defaultManager createDirectoryAtPath:Cd withIntermediateDirectories:1 attributes:0 error:0];Cd=[Cd stringByAppendingString:@"/"];Qp=[Cd stringByAppendingString:@"queue"];o=g(1);
if(0){}
Is(ls){if([A count]>2){for(x in F(Nt,@"&&folder=%@",O(Fd,A[2])))[w addObject:@[Si(x),V(x,title)?:@"",[V(x,modificationDate)description]?:z]];P(@"id title modified",w);}else{for(x in F(@"ICAccount",@""))[w addObject:@[@"account",Si(x),V(x,localizedName)?:@"",z]];for(x in F(Fd,@""))[w addObject:@[@"folder",Si(x),V(x,localizedTitle)?:@"",Si(V(x,parent)?:V(x,account))]];P(@"type id title parent",w);}}
Is(cat)Q(O(Nt,g(2)));
Is(grep){id d=Nw;for(x in F(Nt,@""))if(!Lk(x)&&[V(x,noteAsPlainText)localizedCaseInsensitiveContainsString:g(2)])[([V(V(x,folder),folderType)intValue]==1||[V(V(x,folder),markedForDeletion)boolValue]?d:w)addObject:Gr(x)];[w addObjectsFromArray:d];P(@"id title folder",w);}
Is(new){g(3);H(x=[K(ICNote) newEmptyNoteInFolder:O(Fd,g(2))],0);Z(I(x));}
Is(add){g(3);H(x=O(Nt,g(2)),3);Q(x);}
Is(set){E(x=O(Nt,g(2)),^(id s){int i=j(g(3));if([[[G string]substringWithRange:B[i]]containsString:@"\uFFFC"])X("line %d holds an attachment\n",i)[s replaceCharactersInRange:R[i]withAttributedString:Y(g(4),[[G attributesAtIndex:B[i].location effectiveRange:0]mutableCopy],[y(i)mutableCopy]?:N(3),R[i].length>B[i].length?@"\n":@"")];});Q(x);}
else if([@[@"tick",@"untick"]containsObject:o]){E(x=O(Nt,g(2)),^(id s){int i=j(g(3));id p=[y(i)mutableCopy];if(T(p)-103)X("line %d is not a checklist item\n",i)W(p,todo,[V(p,todo)todoWithDone:[o length]<5]);[G enumerateAttributesInRange:R[i]options:0 usingBlock:^(id d,NSRange r,BOOL*_){d=[d mutableCopy];d[@"TTStyle"]=p;[w addObject:@[[NSValue valueWithRange:r],d]];}];for(id e in w)[s setAttributes:e[1]range:[e[0]rangeValue]];});Q(x);}
Is(mv){D(x=O(Nt,g(2)),O(Fd,g(3)));S();Z(I(x));}
Is(rm){D(x=O(Nt,g(2)),0);S();Z(I(x));}
Is(mkdir){g(2);f=[A count]>3?F(@"ICAccount",@"&&(identifier BEGINSWITH[c]%@||name=%@)",[A[3]length]>3?A[3]:@"-",A[3]):0;f=f?[f count]-1?0:f[0]:[K(ICAccount) localAccountInContext:M];x=f?[K(ICFolder) newFolderInAccount:f]:[K(ICFolder) newFolderInParentFolder:O(Fd,g(3))];W(x,title,A[2]);W(x,dateForLastTitleModification,NSDate.date);Ch(x)S();Po[Kc addObject:x];Z(I(x));}
Is(rmdir){f=O(Fd,g(2));if([V(f,folderType)intValue]||[F(Fd,@"&&parent=%@",f)count]||f==V(V(f,account),defaultFolder))X("won't remove that folder\n")o=I(f);for(x in F(Nt,@"&&folder=%@",f))D(x,0);[K(ICFolder) deleteFolder:f];S();Po Z(o);}
Is(sync){Fg=1;Dl=Lo([Cd stringByAppendingString:@"lock"],LOCK_EX);Dr();for(x in Qa(0,0))[w addObject:@[Sh(x,Al()),Er[x]?:@"not uploaded yet"]];P(@"id error",w);if([w count])exit(1);}
else if([o isEqual:@"--drain"]){if((Dl=Lo([Cd stringByAppendingString:@"lock"],LOCK_EX|LOCK_NB))>=0)Dr();}
else g(99);id u=Nw;for(x in Kc)if([V(V([x isKindOfClass:K(ICNote)]?V(x,folder):x,account),accountType)intValue]==1)[u addObject:I(x)];if([Kc count]&&[Qa(u,0)count])Sp();}
