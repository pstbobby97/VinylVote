
 VinylVote  FanGoverned Record Label with STX Holder Voting

VinylVote is a Clarity smart contract that decentralizes record label management through democratic voting by STX holders. The community proposes artists to sign and songs to promote, then votes on these proposals to shape the label's roster and direction.

 Overview

VinylVote transforms traditional record label governance by putting power directly in the hands of fans and token holders. Every major decision—from artist signings to song promotions—is determined by transparent, blockchainbased voting.

 Key Features

 Governance
 Democratic Voting: STX holders vote on all major label decisions
 Transparent Process: All proposals and votes recorded immutably onchain
 CommunityDriven: Any community member can propose artists or songs
 Majority Rule: Proposals approved when votes exceed 50% threshold

 Artist Management
 Propose new artists with genre and background information
 Community votes on artist signings
 Approved artists permanently recorded with vote counts
 Complete history of all artist proposals and outcomes

 Song Promotion
 Propose songs for label promotion
 Community votes on promotional priority
 Promoted songs tracked with promotion vote counts
 Archive of all promotion proposals

 Voting Mechanics
 Configurable voting periods (10 to 52,560 blocks)
 One vote per address per proposal
 Realtime vote counting and tracking
 Automatic finalization after voting closes

 Smart Contract Functions

 Public Functions

 proposeartist
Submit a new artist proposal for community voting.

(proposeartist artistname genre description votingperiod)

Parameters:
 artistname (stringutf8 256): Name of the artist
 genre (stringutf8 128): Primary music genre
 description (stringutf8 512): Artist background and bio
 votingperiod (uint): Number of blocks for voting (1052,560)

Returns: { proposalid: uint, votingendsat: uint }

 proposesong
Submit a new song proposal for community promotion voting.

(proposesong songtitle artist description votingperiod)

Parameters:
 songtitle (stringutf8 256): Title of the song
 artist (stringutf8 128): Performing artist name
 description (stringutf8 512): Song details and context
 votingperiod (uint): Number of blocks for voting (1052,560)

Returns: { proposalid: uint, votingendsat: uint }

 voteartist
Vote on an active artist proposal (yes/no).

(voteartist proposalid vote)

Parameters:
 proposalid (uint): ID of the artist proposal
 vote (bool): true for yes, false for no

Returns: { proposalid: uint, vote: bool }

 votesong
Vote on an active song proposal (yes/no).

(votesong proposalid vote)

Parameters:
 proposalid (uint): ID of the song proposal
 vote (bool): true for yes, false for no

Returns: { proposalid: uint, vote: bool }

 finalizeartistproposal
Close voting and approve artist if majority votes yes (must call after voting period ends).

(finalizeartistproposal proposalid)

Parameters:
 proposalid (uint): ID of the artist proposal to finalize

Returns: { artistid: uint, votes: uint } (artist ID if approved)

 finalizesongproposal
Close voting and promote song if majority votes yes (must call after voting period ends).

(finalizesongproposal proposalid)

Parameters:
 proposalid (uint): ID of the song proposal to finalize

Returns: { songid: uint, votes: uint } (song ID if promoted)

 ReadOnly Functions

 getartistproposal
Retrieve full details of an artist proposal.

(getartistproposal proposalid)


 getsongproposal
Retrieve full details of a song proposal.

(getsongproposal proposalid)


 getartistvotecount
Get current vote counts for an artist proposal.

(getartistvotecount proposalid)

Returns: { yesvotes: uint, novotes: uint, totalvoters: uint }

 getsongvotecount
Get current vote counts for a song proposal.

(getsongvotecount proposalid)

Returns: { yesvotes: uint, novotes: uint, totalvoters: uint }

 getapprovedartist
Retrieve details of an approved artist.

(getapprovedartist artistid)


 getpromotedsong
Retrieve details of a promoted song.

(getpromotedsong songid)


 gettotalapprovedartists
Get the total number of approved artists.

(gettotalapprovedartists)


 gettotalpromotedsongs
Get the total number of promoted songs.

(gettotalpromotedsongs)


 hasvotedartist
Check if an address has voted on a specific artist proposal.

(hasvotedartist proposalid voter)


 hasvotedsong
Check if an address has voted on a specific song proposal.

(hasvotedsong proposalid voter)


 Voting Example

 1. Propose an Artist

(contractcall? .vinylvote proposeartist
  u"The Midnight Collective"
  u"Synthwave"
  u"Rising synthwave band from Los Angeles with innovative electronic soundscapes"
  u26)

This creates a proposal with a 26block voting period (~3.5 hours on Stacks).

 2. Vote on the Proposal
Community members vote:

(contractcall? .vinylvote voteartist u0 true)


 3. Check Vote Status

(contractcall? .vinylvote getartistvotecount u0)

Returns: { yesvotes: 50, novotes: 30, totalvoters: 80 }

 4. Finalize After Voting Ends
Once the voting period closes:

(contractcall? .vinylvote finalizeartistproposal u0)

If yesvotes > novotes, the artist is approved and added to the registry.

 Voting Parameters

 Minimum Voting Period: 10 blocks (~1.4 hours)
 Maximum Voting Period: 52,560 blocks (~1 year)
 Approval Threshold: Majority (>50% yes votes)
 Duplicate Vote Prevention: One vote per address per proposal
 Vote Finality: Voting period must completely close before finalization

 Error Codes

 u401 (ERR_UNAUTHORIZED): Unauthorized access attempt
 u404 (ERR_NOT_FOUND): Proposal not found
 u409 (ERR_ALREADY_EXISTS): Duplicate proposal
 u400 (ERR_INVALID_INPUT): Invalid input parameters
 u410 (ERR_VOTING_CLOSED): Voting period has ended
 u411 (ERR_ALREADY_VOTED): Address has already voted on this proposal

 Security Considerations

 Vote Authenticity: Each voter is verified by Stacks principal address
 Double Voting Prevention: Maps track voter participation in each proposal
 Immutable Records: All votes and approvals are permanent onchain
 Transparent Voting: All vote counts and proposal details are publicly queryable
 TimeLocked Voting: Voting periods are enforced via block height

 Governance Model

VinylVote implements a simple direct democracy model:
1. Any community member can propose artists or songs
2. STX holders vote during the proposal's active period
3. Votes are tallied automatically upon finalization
4. Proposals approved if majority votes yes
5. Approved content is permanently recorded and queryable

 Technical Stack

 Blockchain: Bitcoin L2 via Stacks
 Smart Contract Language: Clarity
 Governance Model: Direct Democracy (Majority Rule)

 Installation & Testing

1. Clone the repository
2. Install Clarinet: brew install clarinet
3. Run tests: clarinet test
4. Verify contract: clarinet check

 Future Enhancements

 Weighted voting by STX holdings
 Proposal cooldown periods
 Artist contract terms storage
 Revenue share tracking
 Content moderation flags
 Multistage voting (prescreening)

 License

Duallicensed under MIT and Apache 2.0

 Author

VinylVote Protocol

 Support

For issues, feature requests, or questions, please open an issue or contact the development team.
