"
I select every change in the commit browser, so that all of them are committed.
"
Class {
	#name : 'IceTipSelectAllChangesCommand',
	#superclass : 'IceTipCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'accessing - defaults' }
IceTipSelectAllChangesCommand class >> defaultDescription [

	^ 'Select every change, to commit all of them'
]

{ #category : 'accessing - defaults' }
IceTipSelectAllChangesCommand class >> defaultName [

	^ 'Select all'
]

{ #category : 'executing' }
IceTipSelectAllChangesCommand >> execute [

	self context selectAllChanges
]

{ #category : 'accessing' }
IceTipSelectAllChangesCommand >> iconName [

	^ #checkboxSelected
]
