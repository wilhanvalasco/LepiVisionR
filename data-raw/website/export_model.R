load("R/sysdata.rda"); m<-lv_default_model; t<-m$trees; str(m,vec.len=2); n<-length(t$left)
con<-file("website/assets/model.bin","wb"); writeBin(as.integer(c(n,length(t$root))),con,size=4); writeBin(as.integer(t$root),con,size=4)
leaf<-t$left<=0; writeBin(as.integer(ifelse(leaf,0,t$left)),con,size=4); writeBin(as.integer(ifelse(leaf,0,t$right)),con,size=4); writeBin(as.double(ifelse(leaf,t$prob,t$cut)),con,size=8); f<-as.integer(t$feature); f[is.na(f)]<-0L; writeBin(as.integer(ifelse(leaf,0L,f)),con,size=1); close(con)
cat("threshold",format(m$threshold,digits=15),"side",m$side,"range feat",range(f),"\n")
