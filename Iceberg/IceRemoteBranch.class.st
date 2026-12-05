"
I am a remote tracked branch. I am a copy to a branch that exists in a remote. I can thus only synchronize myself with the external repository through fetches and with the local branches.

  branch fetch.
  branch fetchFrom:.

  branch outgoingCommits.
  branch hasOutgoingCommits.
"
Class {
	#name : 'IceRemoteBranch',
	#superclass : 'IceBranch',
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'comparing' }
IceRemoteBranch >> = aBranch [

	^ (aBranch isKindOf: IceCommitish) and: [ aBranch isRemote and: [ self name = aBranch name ] ]
]

{ #category : 'API - checkout' }
IceRemoteBranch >> checkout: aCheckoutStrategy [

	| localBranch |

	self repository
		branchNamed: self shortName
		ifPresent: [ :existingBranch | localBranch := self handleBranchConflictWith: existingBranch ]
		ifAbsent: [ localBranch := self repository createBranch: self shortName inCommit: self commit ].

	localBranch ifNil: [ ^ nil ].

	aCheckoutStrategy committish: localBranch.
	^ localBranch checkout: aCheckoutStrategy
]

{ #category : 'API - actions' }
IceRemoteBranch >> checkoutWithStrategy: aCheckoutStrategy [
	"checkouts a remote branch"

	"if there is a local branch with that name, checkout it (it will be that what you want, you will need to do 
	a pull later)"	
	self repository localBranches
		detect: [ :each | each name = self shortName ]
		ifFound: [ :each | ^ each checkout ].
	"there are no local repositories. First we need to create one."
	self repository
		createBranch: self shortName 
		inCommit: self commit.
	"then we can do the checkout"
	^ super checkoutWithStrategy: aCheckoutStrategy
]

{ #category : 'handling' }
IceRemoteBranch >> handleBranchConflictWith: existingBranch [

	| dialog |
	dialog := IceTipBranchConflictResolutionDialog onRepository: self repository remoteBranch: self existingBranch: existingBranch.
	dialog openModal.

	^ dialog resultBranch
]

{ #category : 'comparing' }
IceRemoteBranch >> hash [

	^ self name hash
]

{ #category : 'API - remotes' }
IceRemoteBranch >> incomingCommits [
	^ #()
]

{ #category : 'testing' }
IceRemoteBranch >> isRemote [

	^ true
]

{ #category : 'API - remotes' }
IceRemoteBranch >> outgoingCommits [
	^ #()
]

{ #category : 'accessing' }
IceRemoteBranch >> remote [
	^ repository remoteNamed: self remoteName
]

{ #category : 'accessing' }
IceRemoteBranch >> shortName [
	^ self name copyAfter: $/
]
