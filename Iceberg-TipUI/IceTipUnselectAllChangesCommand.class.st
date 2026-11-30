"
I unselect every change in the commit browser, so that only the changes selected afterwards are committed.
"
Class {
	#name : 'IceTipUnselectAllChangesCommand',
	#superclass : 'IceTipCommand',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'accessing - defaults' }
IceTipUnselectAllChangesCommand class >> defaultDescription [

	^ 'Unselect every change, to commit only the ones selected next'
]

{ #category : 'accessing - defaults' }
IceTipUnselectAllChangesCommand class >> defaultName [

	^ 'Unselect all'
]

{ #category : 'executing' }
IceTipUnselectAllChangesCommand >> execute [

	self context unselectAllChanges
]

{ #category : 'accessing' }
IceTipUnselectAllChangesCommand >> iconName [

	^ #checkboxUnselected
]
