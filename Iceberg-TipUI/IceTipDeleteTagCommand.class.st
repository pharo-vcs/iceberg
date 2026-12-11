"
Command that deletes the selected tag
"
Class {
	#name : 'IceTipDeleteTagCommand',
	#superclass : 'IceTipRemotesTreeCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceTipDeleteTagCommand class >> defaultDescription [

	^ 'Delete this tag for this repository'
]

{ #category : 'defaults' }
IceTipDeleteTagCommand class >> defaultName [

	^ 'Delete tag'
]

{ #category : 'testing' }
IceTipDeleteTagCommand >> actsOnTag: aRemoteModel [

	^ true
]

{ #category : 'executing' }
IceTipDeleteTagCommand >> execute [

	self tagModel newDeleteAction executeWithContext: self context
]

{ #category : 'accessing' }
IceTipDeleteTagCommand >> iconName [

	^ #delete
]

{ #category : 'execution' }
IceTipDeleteTagCommand >> tagModel [

	^ self item
]
