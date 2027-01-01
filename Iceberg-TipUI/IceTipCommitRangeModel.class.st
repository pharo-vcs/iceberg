"
I am the model of a range of commits, between my commit and another one.

## Variables

### Instance variables

- **toCommit** (`IceCommit`): the commit that ends the range.
"
Class {
	#name : 'IceTipCommitRangeModel',
	#superclass : 'IceTipCommitishModel',
	#instVars : [
		'toCommit'
	],
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipCommitRangeModel >> commitModels [

	| commits |
	
	commits := self fromCommit withCommitWalkDo: [ :walk |
		           walk
			           uptoCommit: self toCommit;
			           commit ].

	^ commits collect: [ :each |
		  IceTipCommitModel repositoryModel: self repositoryModel on: each ]
]

{ #category : 'accessing' }
IceTipCommitRangeModel >> fromCommit [
	^ self entity
]

{ #category : 'accessing' }
IceTipCommitRangeModel >> name [
	^ 'Commits from {1} to {2}' format: { 
		self fromCommit shortId. 
		self toCommit shortId }
]

{ #category : 'accessing' }
IceTipCommitRangeModel >> toCommit [
	^ toCommit
]

{ #category : 'accessing' }
IceTipCommitRangeModel >> toCommit: anObject [
	toCommit := anObject
]
