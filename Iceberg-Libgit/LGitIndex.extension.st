Extension { #name : 'LGitIndex' }

{ #category : '*Iceberg-Libgit' }
LGitIndex >> index_read_tree: tree [

	^ self ffiCallSafely: #( LGitReturnCodeEnum git_index_read_tree #( self , LGitTree tree ) ) options: #(  )
]

{ #category : '*Iceberg-Libgit' }
LGitIndex >> readTree: aLGitTree [
	"Replace my entries by the ones of the tree."

	self withReturnHandlerDo: [ self index_read_tree: aLGitTree ]
]
