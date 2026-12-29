"
I am the project of a repository that has no project file yet, so Iceberg knows the project must still be configured.
"
Class {
	#name : 'IceUnbornProject',
	#superclass : 'IceAbstractProject',
	#category : 'Iceberg-Project',
	#package : 'Iceberg',
	#tag : 'Project'
}

{ #category : 'testing' }
IceUnbornProject >> isUnborn [
	
	^ true
]

{ #category : 'testing' }
IceUnbornProject >> readOnlyVersion [

	^ IceInvalidProject onCommitish: commitish
]

{ #category : 'accessing' }
IceUnbornProject >> sourceDirectory [

	"Tricky method.
	If we are in an unborn project, it means the user has not configured meta-data on it yet.
	In that case, return the empty source directory"
	^ ''
]
