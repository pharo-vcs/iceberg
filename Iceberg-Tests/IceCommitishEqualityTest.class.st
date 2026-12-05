"
I check that the equality of commitishes (`IceBranch`, `IceRemoteBranch`, `IceNoCommit`, `IceUnbornBranch`) answers false, instead of raising an error, when the other object is not a commitish.
"
Class {
	#name : 'IceCommitishEqualityTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Core',
	#package : 'Iceberg-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
IceCommitishEqualityTest >> testLocalBranchIsEqualToTheSameBranch [

	self
		assert: (IceGitLocalBranch named: 'refs/heads/master' inRepository: nil)
		equals: (IceGitLocalBranch named: 'refs/heads/master' inRepository: nil)
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testLocalBranchIsNotEqualToANonCommitish [

	self deny: (IceGitLocalBranch named: 'refs/heads/master' inRepository: nil) = 4
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testNoCommitIsEqualToAnotherNoCommit [

	self assert: IceNoCommit new equals: IceNoCommit new
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testNoCommitIsNotEqualToANonCommitish [

	self deny: IceNoCommit new = 4
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testRemoteBranchIsNotEqualToANonCommitish [

	self deny: (IceGitRemoteBranch named: 'refs/remotes/origin/master' inRepository: nil) = 4
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testUnbornBranchIsEqualToAnotherUnbornBranch [

	self assert: IceUnbornBranch new equals: IceUnbornBranch new
]

{ #category : 'tests' }
IceCommitishEqualityTest >> testUnbornBranchIsNotEqualToANonCommitish [

	self deny: IceUnbornBranch new = 4
]
