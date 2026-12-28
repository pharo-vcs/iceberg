"
I am signaled when an operation needs a remote and the repository has none.
"
Class {
	#name : 'IceNoRemote',
	#superclass : 'IceError',
	#category : 'Iceberg-Errors',
	#package : 'Iceberg',
	#tag : 'Errors'
}

{ #category : 'visiting' }
IceNoRemote >> acceptError: aVisitor [

	aVisitor visitNoRemote: self
]
