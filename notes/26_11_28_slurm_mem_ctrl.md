# Setting memory limits for slurm

I wanted to make sure jobs didn't exceed memory availability for slurm jobs on my desktop, since that could cause the whole file sharing to crash, killing pipelines.

First, I upated the slurm.conf, adding 3 new lines:

```
JobAcctGatherType=jobacct_gather/linux
JobAcctGatherParams=OverMemoryKill
JobAcctGatherFrequency=10
```

Then, I ran this command to set the limit on my desktop.
```bash
sudo systemctl set-property slurmd.service MemoryMax=28G MemorySwapMax=0
```

