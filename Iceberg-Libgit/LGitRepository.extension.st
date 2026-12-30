Extension { #name : 'LGitRepository' }

{ #category : '*Iceberg-Libgit' }
LGitRepository >> cleanUpState [
	"Forget the merge, revert or cherry-pick in progress, as git checkout does. git_repository_state_cleanup would also forget a rebase, a bisect or a sequence of cherry-picks, which git checkout keeps."

	| directory |
	directory := (self withReturnHandlerDo: [ self repository_path ]) asFileReference.
	#( 'MERGE_HEAD' 'MERGE_MODE' 'MERGE_MSG' 'SQUASH_MSG' 'AUTO_MERGE' 'REVERT_HEAD' 'CHERRY_PICK_HEAD' ) do: [ :each |
		(directory / each) ensureDelete ]
]

{ #category : '*Iceberg-Libgit' }
LGitRepository >> repository_path [

	^ self ffiCallSafely: #( String git_repository_path #( self ) ) options: #(  )
]
