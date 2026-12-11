"
Command that deletes the selected remote
"
Class {
	#name : 'IceTipDeleteRemoteCommand',
	#superclass : 'IceTipRemotesTreeCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceTipDeleteRemoteCommand class >> defaultDescription [

	^ 'Delete this remote for this repository'
]

{ #category : 'defaults' }
IceTipDeleteRemoteCommand class >> defaultName [

	^ 'Delete remote'
]

{ #category : 'testing' }
IceTipDeleteRemoteCommand >> actsOnRemote: aRemoteModel [

	^ true
]

{ #category : 'executing' }
IceTipDeleteRemoteCommand >> execute [

	self remoteModel newDeleteAction executeWithContext: self context
]

{ #category : 'accessing' }
IceTipDeleteRemoteCommand >> iconName [

	^ #delete
]

{ #category : 'execution' }
IceTipDeleteRemoteCommand >> remoteModel [

	^ self item
]
