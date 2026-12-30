"
I check that the equality of commitishes (`IceBranch`, `IceRemoteBranch`, `IceNoCommit`, `IceUnbornBranch`) answers false, instead of raising an error, when the other object is not a commitish or is another kind of commitish.
"
Class {
	#name : 'IceCommitishEqualityTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Core',
	#package : 'Iceberg-Tests',
	#tag : 'Core'
}

{ #category : 'helpers' }
IceCommitishEqualityTest >> assertDifferentFromAllOthers: aCommitish [
	"Check that comparing aCommitish answers false, instead of raising an error, for objects that are not commitishes and for the commitishes of the other kinds. deny:equals: sends #= to its second argument, so aCommitish has to be the second one."

	self deny: 4 equals: aCommitish.
	self deny: nil equals: aCommitish.
	self commitishes
		reject: [ :each | each class = aCommitish class ]
		thenDo: [ :each | self deny: each equals: aCommitish ]
]

{ #category : 'helpers' }
IceCommitishEqualityTest >> commitishes [
	"One commitish of each kind."

	^ {
		  self localBranch.
		  self remoteBranch.
		  IceNoCommit new.
		  IceUnbornBranch new.
		  IceGitCommit new.
		  IceUnknownCommit new }
]

{ #category : 'helpers' }
IceCommitishEqualityTest >> localBranch [

	^ IceGitLocalBranch named: 'refs/heads/master' inRepository: nil
]

{ #category : 'helpers' }
IceCommitishEqualityTest >> remoteBranch [

	^ IceGitRemoteBranch named: 'refs/remotes/origin/master' inRepository: nil
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testLocalBranchIsDifferentFromOtherObjects [

	self assertDifferentFromAllOthers: self localBranch
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testLocalBranchIsEqualToTheSameBranch [

	self assert: self localBranch equals: self localBranch.
	self assert: self localBranch hash equals: self localBranch hash
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testLocalBranchesWithDifferentNamesAreDifferent [

	self deny: (IceGitLocalBranch named: 'refs/heads/dev' inRepository: nil) equals: self localBranch
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testNoCommitIsDifferentFromOtherObjects [

	self assertDifferentFromAllOthers: IceNoCommit new
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testNoCommitIsEqualToAnotherNoCommit [

	self assert: IceNoCommit new equals: IceNoCommit new.
	self assert: IceNoCommit new hash equals: IceNoCommit new hash
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testRemoteBranchIsDifferentFromOtherObjects [

	self assertDifferentFromAllOthers: self remoteBranch
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testRemoteBranchIsEqualToTheSameBranch [

	self assert: self remoteBranch equals: self remoteBranch.
	self assert: self remoteBranch hash equals: self remoteBranch hash
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testUnbornBranchIsDifferentFromOtherObjects [

	self assertDifferentFromAllOthers: IceUnbornBranch new
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testUnbornBranchIsEqualToAnotherUnbornBranch [

	self assert: IceUnbornBranch new equals: IceUnbornBranch new.
	self assert: IceUnbornBranch new hash equals: IceUnbornBranch new hash
]
