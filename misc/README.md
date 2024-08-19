# NFS server

This folder contains the Kubernetes resources definitions to create a NFS server in 
a Kubernetes cluster. The final goal is to expose a single PersistentVolumeClaim that
can be used by several pods on the cluster ("`ReadWriteMany`"), while retaining the data, in an environment where no external storage (cloud storage) is available.

Based on:
- https://github.com/kubernetes/examples/tree/master/staging/volumes/nfs
- https://github.com/GoogleCloudPlatform/nfs-server-docker

## Background
In a Cloud environment, and in particular in a Kubernetes cluster, storage can be provided by the Cloud provider. Kubernetes offers the option to use such storage medium through [`PersistentVolume`](https://kubernetes.io/docs/concepts/storage/persistent-volumes/). 

A Kubernetes Pod can then request storage from this `PersistentVolume` through a `PersistentVolumeClaim`.

In this folder, we aim at creating a `PersistentVolume` where data is located on a single node of the cluster, but available to other nodes. The intent is to provide a shared storage between several pods, in an environment where no other source of shared storage is available.

## Setup

1. Create the NFS server deployment
```
kubectl create -f nfs-server.yaml
```
This command creates:
- A `PersistentVolumeClaim`, using local storage (name: `nfs-server-pvc`).
- A `Deployment` for running NFS server (name: `nfs-server`).
- A `Service` exposing the NFS server to the cluster (name: `nfs-server`).

2. Retrieve the NFS server IP address:
```
kubectl get services nfs-server
```

3. In `pv-nfs.yaml`, replace `nfs-server.default.svc.cluster.local` by the IP of the NFS server (addressing the server by its domain name is not supported yet on Kubernetes).

4. Create the `PersistentVolume` for NFS:
```
kubectl create -f pv-nfs.yaml
```
This creates a `PersistentVolume` (name: `nfs`), which rely on the NFS server for storage.

5. Create the `PersistentVolumeClaim` for use by the end-user application.
```
kubectl create -f pvc-autodock.yaml
```

This creates a `PersistentVolumeClaim` (name: `pvc-autodock`).

## Summary of created resources

|Resource type|Resource name|Description|
|-----|-----|-----|
|PersistentVolumeClaim|nfs-server-pvc|PVC to be used by the NFS server, requests local node storage, where actual data is to be located|
|Deployment|nfs-server|NFS server|
|Service|nfs-server|Service associated with the NFS server|
|PersistentVolume|nfs|PV to expose NFS storage to end-user|
|PersistentVolumeClaim|pvc-autodock|PVC to be used by the application|