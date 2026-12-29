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
	"When the image is out of sync, I am executed a second time after the merge of the external commits.
	The diff is computed again, because the one made before the merge would remove the external changes from the commit."

	self validateCanCommit.
	self application informUser: 'Committing...' during: [
		diff reset.
		self workingCopy commitChanges: (diff copyWithOnly: items) withMessage: message ].
	Iceberg announcer announce: (IceRepositoryModified for: self repository).
	Iceberg announcer announce: (IceCommited for: self repository)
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
