# Numerical validation of pathweave against published results and independent software.
# Run from the package root. Needs: pathweave, lavaan, semTools, psych. Uses public or simulated data only.
suppressMessages({library(pathweave);library(lavaan);loadNamespace("semTools");loadNamespace("psych")}); options(warn=-1)
out<-list(); add<-function(area,what,mine,ref,src,tol=1e-3) {out[[length(out)+1]]<<-data.frame(area,what,pathweave=as.numeric(mine),reference=as.numeric(ref),source=src,ok=abs(as.numeric(mine)-as.numeric(ref))<=tol)}
pth<-function(a,b) list(from=a,to=b,label=""); mod<-function(x,y,w) list(predictor=x,outcome=y,moderator=w)
W<-function(...) pathweave::pathweave(...)
# 1 published CFA / SEM
hs<-HolzingerSwineford1939
r<-W(data=hs,factors=list(list(label="visual",vars=paste0("x",1:3)),list(label="textual",vars=paste0("x",4:6)),list(label="speed",vars=paste0("x",7:9))))
f<-r$fitTable$asDF; pub<-c(chisq=85.306,df=24,cfi=.931,tli=.896,rmsea=.092,srmr=.065)
for(k in names(pub)) add("CFA (Holzinger-Swineford)",k,f[[k]],pub[[k]],"Rosseel (2012)",6e-4)
hz<-hs; hz[paste0("x",1:9)]<-scale(hs[paste0("x",1:9)])
fit<-cfa("visual=~x1+x2+x3\ntextual=~x4+x5+x6\nspeed=~x7+x8+x9",hz)
av<-semTools::AVE(fit); cr<-semTools::compRelSEM(fit,obs.var=FALSE); ht<-semTools::htmt("visual=~x1+x2+x3\ntextual=~x4+x5+x6\nspeed=~x7+x8+x9",hs,htmt2=FALSE)
rt<-r$reliabilityTable$asDF; dt<-r$discriminantTable$asDF
for(l in rt$latent){add("Reliability",paste("AVE",l),rt$ave[rt$latent==l],av[[l]],"semTools");add("Reliability",paste("CR",l),rt$cr[rt$latent==l],cr[[l]],"semTools",.001)
 v<-list(visual=paste0("x",1:3),textual=paste0("x",4:6),speed=paste0("x",7:9))[[l]]; add("Reliability",paste("alpha",l),rt$alpha[rt$latent==l],suppressMessages(psych::alpha(hs[v])$total$raw_alpha),"psych")}
for(i in seq_len(nrow(dt))) add("Reliability",paste("HTMT",dt$factor1[i],dt$factor2[i]),dt$htmt[i],max(ht[dt$factor1[i],dt$factor2[i]],ht[dt$factor2[i],dt$factor1[i]],na.rm=TRUE),"semTools",.001)
# invariance
ri<-W(data=hs,factors=list(list(label="visual",vars=paste0("x",1:3)),list(label="textual",vars=paste0("x",4:6)),list(label="speed",vars=paste0("x",7:9))),groupVar="school",runInvariance=TRUE)
iv<-ri$invarianceTable$asDF; ref<-c(115.851,124.044,164.103,181.511); for(i in 1:4) add("Invariance (by school)",iv$model[i],iv$chisq[i],ref[i],"lavaan tutorial",6e-4)
# 2 OLS (PROCESS) models on demo
d<-read.csv("data/amos_demo.csv"); d$X<-rowMeans(d[paste0("s",1:4)]);d$M<-rowMeans(d[paste0("e",1:4)]);d$Y<-rowMeans(d[paste0("p",1:4)]);d$W<-rowMeans(d[paste0("w",1:3)]); d$M2<-rowMeans(d[c("w1","w2")])*.3+d$s1*.4+.2*d$e1
P<-list(pth("X","M"),pth("M","Y"),pth("X","Y"))
a<-lm(M~X,d);b<-lm(Y~X+M,d); r<-W(data=d,obsVars=c("X","M","Y"),paths=P); it<-r$indirectTable$asDF; S<-"OLS regression (PROCESS algorithm)"
add("Model 4","indirect",it$est[it$effectType=="Specific Indirect"],coef(a)["X"]*coef(b)["M"],S,1e-6); add("Model 4","total",it$est[it$effectType=="Total"],coef(lm(Y~X,d))["X"],S,1e-6)
add("Model 4","indirect (psych)",it$est[it$effectType=="Specific Indirect"],psych::mediate(Y~X+(M),data=d,n.iter=50,plot=FALSE)$ab[1],"psych::mediate",1e-3)
cn<-d; cn$Xc<-d$X-mean(d$X); cn$Wc<-d$W-mean(d$W)
# M1
m1<-lm(Y~Xc*Wc,cn); r<-W(data=d,obsVars=c("X","Y","W"),paths=list(pth("X","Y")),moderations=list(mod("X","Y","W")),slopesSigOnly=FALSE); s<-r$simpleSlopesTable$asDF; sdw<-sd(d$W)
add("Model 1","interaction",{q<-r$regressionsTable$asDF;q$est[q$role=="Moderation"]},coef(m1)["Xc:Wc"],S,1e-6); for(i in 1:3) add("Model 1",paste("slope",s$level[i]),s$slope[i],coef(m1)["Xc"]+c(-1,0,1)[i]*sdw*coef(m1)["Xc:Wc"],S,1e-3)
# M7
m7<-lm(M~Xc*Wc,cn); r<-W(data=d,obsVars=c("X","M","Y","W"),paths=P,moderations=list(mod("X","M","W"))); add("Model 7","index of moderated mediation",r$modMedTable$asDF$imm[1],coef(m7)["Xc:Wc"]*coef(b)["M"],S,1e-6)
# M14
cn$Mc<-d$M-mean(d$M); m14<-lm(Y~Xc+Mc*Wc,cn); r<-W(data=d,obsVars=c("X","M","Y","W"),paths=P,moderations=list(mod("M","Y","W"))); add("Model 14","index of moderated mediation",r$modMedTable$asDF$imm[1],coef(a)["X"]*coef(m14)["Mc:Wc"],S,1e-6)
# M58
r<-W(data=d,obsVars=c("X","M","Y","W"),paths=P,moderations=list(mod("X","M","W"),mod("M","Y","W"))); mm<-r$modMedTable$asDF; for(i in 1:3){w<-c(-1,0,1)[i]*sdw; add("Model 58",mm$stage[i],mm$imm[i],(coef(m7)["Xc"]+w*coef(m7)["Xc:Wc"])*(coef(m14)["Mc"]+w*coef(m14)["Mc:Wc"]),S,1e-3)}
# serial Model 6
r<-W(data=d,obsVars=c("X","M","M2","Y"),paths=list(pth("X","M"),pth("X","M2"),pth("M","M2"),pth("M","Y"),pth("M2","Y"),pth("X","Y"))); it<-r$indirectTable$asDF
c2<-lm(M2~X+M,d);y2<-lm(Y~X+M+M2,d); g<-function(p) it$est[it$pathDesc==p&it$effectType=="Specific Indirect"]
add("Model 6","X-M-Y",g("X → M → Y"),coef(a)["X"]*coef(y2)["M"],S,1e-6);add("Model 6","X-M2-Y",g("X → M2 → Y"),coef(c2)["X"]*coef(y2)["M2"],S,1e-6);add("Model 6","X-M-M2-Y",g("X → M → M2 → Y"),coef(a)["X"]*coef(c2)["M"]*coef(y2)["M2"],S,1e-6)
add("Model 6","total",it$est[it$effectType=="Total"&grepl("^X → Y",it$pathDesc)],coef(lm(Y~X,d))["X"],S,1e-6)
# controls
r<-W(data=d,obsVars=c("X","M","Y"),paths=P,controlVars=c("Age","Edu")); q<-r$regressionsTable$asDF; ac<-lm(M~X+Age+Edu,d);bc<-lm(Y~X+M+Age+Edu,d)
it<-r$indirectTable$asDF; add("Model 4 + covariates","indirect",it$est[it$effectType=="Specific Indirect"][1],coef(ac)["X"]*coef(bc)["M"],S,1e-6)
# bootstrap
set.seed(99); B<-replicate(5000,{i<-sample(300,300,TRUE);z<-d[i,];coef(.lm.fit(cbind(1,z$X),z$M))[2]*coef(.lm.fit(cbind(1,z$X,z$M),z$Y))[3]}); r<-W(data=d,obsVars=c("X","M","Y"),paths=P,medBootstrap=TRUE,bootSamples=5000); it<-r$indirectTable$asDF; q<-quantile(B,c(.025,.975))
add("Model 4 bootstrap","CI lower",it$ci_lower[it$effectType=="Specific Indirect"],q[1],"Independent bootstrap of OLS",.015);add("Model 4 bootstrap","CI upper",it$ci_upper[it$effectType=="Specific Indirect"],q[2],"Independent bootstrap of OLS",.015)
# latent interaction
v<-list(s=paste0("s",1:4),w=paste0("w",1:4)[1:3]); dd<-semTools::indProd(d,var1=c("s1","s2","s3"),var2=c("w1","w2","w3"),match=TRUE,meanC=TRUE,doubleMC=TRUE)
r<-W(data=d,factors=list(list(label="Su",vars=c("s1","s2","s3")),list(label="Au",vars=c("w1","w2","w3")),list(label="Pe",vars=paste0("p",1:4))),structuralModels=list(list(),list(),list("Su")),moderations=list(mod("Su","Pe","Au")),showSyntax=TRUE)
pn<-paste(c("s1","s2","s3"),c("w1","w2","w3"),sep="."); ff<-sem(paste0("Su=~s1+s2+s3\nAu=~w1+w2+w3\nPe=~p1+p2+p3+p4\nI=~",paste(pn,collapse="+"),"\nPe~Su+Au+I"),dd); pe<-parameterEstimates(ff); q<-r$regressionsTable$asDF
add("Latent interaction","interaction B",q$est[q$role=="Moderation"],pe$est[pe$lhs=="Pe"&pe$rhs=="I"],"semTools::indProd + lavaan",.005); add("Latent interaction","chi-square",r$fitTable$asDF$chisq,fitMeasures(ff,"chisq"),"semTools::indProd + lavaan",.05)
# diagnostics
r<-W(data=d,factors=list(list(label="Su",vars=paste0("s",1:4))),showNormality=TRUE,showOutliers=TRUE); mt<-r$mardiaTable$asDF; z<-as.matrix(d[paste0("s",1:4)]);zc<-scale(z,scale=FALSE);D<-zc%*%solve(crossprod(zc)/nrow(zc))%*%t(zc);add("Diagnostics","Mardia skewness",mt$value[1],mean(D^3),"Mardia (1970) formula",1e-6);add("Diagnostics","Mardia kurtosis",mt$value[2],mean(diag(D)^2),"Mardia (1970) formula",1e-6);ot<-r$outliersTable$asDF; md<-mahalanobis(d[paste0("s",1:4)],colMeans(d[paste0("s",1:4)]),cov(d[paste0("s",1:4)])); for(i in 1:3) add("Diagnostics",paste("Mahalanobis d2, rank",i),ot$d_sq[i],sort(md,decreasing=TRUE)[i],"stats::mahalanobis",1e-6)
o<-do.call(rbind,out); rownames(o)<-NULL; o$pathweave<-round(o$pathweave,4);o$reference<-round(o$reference,4); options(width=170); print(o); cat(sum(o$ok),"/",nrow(o),"\n")
if (!all(o$ok)) stop("Validation mismatch")
