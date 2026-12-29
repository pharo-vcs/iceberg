Class {
	#name : 'IceSinglePackageLocalGitRepositoryTest',
	#superclass : 'IceSinglePackageLocalRepositoryTest',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'running' }
IceSinglePackageLocalGitRepositoryTest >> newFixture [
	^ IceSinglePackageFixture inGit
]

{ #category : 'tests - branch' }
IceSinglePackageLocalGitRepositoryTest >> testCreateBranchOnUnknownCommitSignalsUnknownCommitError [

	| unknownCommit |
	unknownCommit := IceUnknownCommit new id: 'f14261792dfea9ea329468bb717cce9f88610b40'.
	[
		self repository createBranch: 'branch-on-unknown-commit' inCommit: unknownCommit.
		self fail ] on: IceUnknownCommitError do: [ :error | self assert: error commitId equals: unknownCommit id ]
]

{ #category : 'tests - branch' }
IceSinglePackageLocalGitRepositoryTest >> testResolveKnownCommitAnswersTheCommit [

	| headCommit |
	headCommit := self repository headCommit.
	self assert: (self repository resolveCommit: headCommit) id equals: headCommit id
]
