lc1 binit 
lc2 binit -v
lc1 bdial 
lc2 bdial -v
lc1 btree 
lc2 btree -v
lc1 bwind 
lc2 bwind -v
lc1 bmouse
lc2 bmouse -v
lc1 bwait 
lc2 bwait -v
plib86 bu bench fi bwait,bmouse,bwind,btree,bdial,binit
erase binit.obj
erase bdial.obj
erase btree.obj
erase bwind.obj
erase bmouse.obj
erase bwait.obj
