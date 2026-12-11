"
I perform a commit
"
Class {
	#name : 'IceTipCommitAction',
	#superclass : 'IceTipAction',
	#instVars : [
		'diff',
		'items',
		'message',
		'workingCopy'
	],
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'execution' }
IceTipCommitAction >> basicExecute [
	self validateCanCommit.
	self application
		informUser: 'Committing...' 
		during: [ 
			self workingCopy
				commitChanges: (diff copyWithOnly: items)
				withMessage: message ].
	Iceberg announcer announce: (IceRepositoryModified for: self repository).
	Iceberg announcer announce: (IceCommited for: self repository).
]

{ #category : 'accessing' }
IceTipCommitAction >> diff [
	^ diff
]

{ #category : 'accessing' }
IceTipCommitAction >> diff: anObject [
	diff := anObject
]

{ #category : 'accessing' }
IceTipCommitAction >> items [
	^ items
]

{ #category : 'accessing' }
IceTipCommitAction >> items: anObject [
	items := anObject
]

{ #category : 'accessing' }
IceTipCommitAction >> message [
	^ message
]

{ #category : 'accessing' }
IceTipCommitAction >> message: anObject [
	message := anObject
]

{ #category : 'validation' }
IceTipCommitAction >> validateCanCommit [
	self validateMessageNotEmpty
]

{ #category : 'validation' }
IceTipCommitAction >> validateChangeListNotEmpty [
	"If there are no selected changed, no point on committing :)"
	
	items ifEmpty: [ IceNothingToCommit signal ]
]

{ #category : 'validation' }
IceTipCommitAction >> validateMessageNotEmpty [
	self message ifEmpty: [ IceNoCommitMessage signal ]
]

{ #category : 'accessing' }
IceTipCommitAction >> workingCopy [
	^ workingCopy
]

{ #category : 'accessing' }
IceTipCommitAction >> workingCopy: aWorkingCopy [

	workingCopy := aWorkingCopy
]
