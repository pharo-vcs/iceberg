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

{ #category : 'tests - queries' }
IceSinglePackageLocalGitRepositoryTest >> testIsAncestorOfBothSidesOfAMerge [

	| initial left right merge |
	initial := self repository headCommit.
	self repository createBranch: 'right' inCommit: initial.
	right := self repository commitIndexWithMessage: 'Right' andParents: { initial }.
	self repository createBranch: 'left' inCommit: initial.
	left := self repository commitIndexWithMessage: 'Left' andParents: { initial }.
	merge := self repository commitIndexWithMessage: 'Merge' andParents: {
		         left.
		         right }.

	self assert: (initial isAncestorOf: merge).
	self assert: (left isAncestorOf: merge).
	self assert: (right isAncestorOf: merge).
	self deny: (left isAncestorOf: right).
	self deny: (merge isAncestorOf: right)
]

{ #category : 'tests - queries' }
IceSinglePackageLocalGitRepositoryTest >> testIsAncestorOfDoesNotReadTheWholeHistory [
	"The repository keeps the last commits it has read: only the two asked about should be there"

	| initial last repository |
	initial := self repository headCommit.
	self repository commitIndexWithMessage: 'Second' andParents: { initial }.
	last := self repository commitIndexWithMessage: 'Third' andParents: { self repository headCommit }.
	repository := IceLibgitRepository new
		              location: self repository location;
		              yourself.

	self deny: ((repository lookupCommit: last id) isAncestorOf: (repository lookupCommit: initial id)).
	self assert: ((repository lookupCommit: initial id) isAncestorOf: (repository lookupCommit: last id)).
	self assertCollection: repository commitCache keys hasSameElements: {
		initial id.
		last id }
]

{ #category : 'tests - queries' }
IceSinglePackageLocalGitRepositoryTest >> testIsAncestorOfIsFalseForACommitMissingFromTheClone [

	| missing |
	missing := IceGitCommit new
		           id: '0123456789012345678901234567890123456789';
		           repository: self repository;
		           yourself.

	self deny: (missing isAncestorOf: self repository headCommit)
]

{ #category : 'tests - queries' }
IceSinglePackageLocalGitRepositoryTest >> testIsAncestorOfIsFalseWithoutACommonAncestor [
	"HEAD names a branch that does not exist yet, so the next commit has no parent"

	| initial head unrelated |
	initial := self repository headCommit.
	head := self repository location / '.git' / 'HEAD'.
	head
		ensureDelete;
		writeStreamDo: [ :stream | stream << 'ref: refs/heads/unrelated' ].
	unrelated := self repository commitIndexWithMessage: 'Unrelated' andParents: {  }.

	self assertEmpty: unrelated ancestors.
	self deny: (unrelated isAncestorOf: initial).
	self deny: (initial isAncestorOf: unrelated)
]

{ #category : 'tests - branch' }
IceSinglePackageLocalGitRepositoryTest >> testResolveKnownCommitAnswersTheCommit [

	| headCommit |
	headCommit := self repository headCommit.
	self assert: (self repository resolveCommit: headCommit) id equals: headCommit id
]
