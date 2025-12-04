import gleam/crypto
import gleam/dict.{type Dict}
import gleam/erlang/process
import gleam/option.{type Option}
import gleam/set.{type Set}
import gleam/time/timestamp.{type Timestamp}

pub type Account {
  Account(
    username: Username,
    upv: Int,
    down: Int,
    subscribed_subreddits: Set(BoardId),
    messages: List(DirectMessage),
  )
}

pub type State {
  State(
    subject: process.Subject(Command),
    accounts: Dict(Username, Account),
    subreddits: Dict(BoardId, Subreddit),
  )
}

pub type Command {
  RegisterAccount(
    username: Username,
    reply_to: process.Subject(Bool),
  )
  EstablishBoard(
    username: Username,
    name: BoardId,
    description: String,
    reply_to: process.Subject(Result(String, String)),
  )
  SubscribeToBoard(
    username: Username,
    subreddit_name: BoardId,
    reply_to: process.Subject(Result(String, String)),
  )
  UnsubscribeFromBoard(
    username: Username,
    subreddit_name: BoardId,
    reply_to: process.Subject(Result(String, String)),
  )
  PublishSubmission(
    username: Username,
    subreddit_id: BoardId,
    content: String,
    title: String,
    reply_to: process.Subject(Result(PostId, String)),
  )
  PostReply(
    username: Username,
    subreddit_id: BoardId,
    post_id: PostId,
    content: String,
    reply_to: process.Subject(Result(CommentId, String)),
  )
  PostNestedReply(
    username: Username,
    subreddit_id: BoardId,
    post_id: PostId,
    parent_comment_id: CommentId,
    content: String,
    reply_to: process.Subject(Result(CommentId, String)),
  )
  CastVote(
    subreddit_id: BoardId,
    username: Username,
    post_id: PostId,
    vote: VoteType,
    reply_to: process.Subject(Result(String, String)),
  )
  RetrieveFeed(
    username: Username,
    reply_to: process.Subject(Result(List(#(BoardId, Submission)), String)),
  )
  RetrieveMessages(
    username: Username,
    reply_to: process.Subject(Result(List(DirectMessage), String)),
  )
  TransmitMessage(
    from_username: Username,
    to_username: Username,
    content: String,
    reply_to: process.Subject(Result(String, String)),
  )
  CalculateReputation(
    sender_username: Username,
    username: Username,
    reply_to: process.Subject(Result(Int, String)),
  )
  CountBoardMembers(
    subreddit_id: BoardId,
    reply_to: process.Subject(Result(Int, String)),
  )
  FindBoards(query: String, reply_to: process.Subject(List(Username)))
  SearchSubreddits(
    query: String,
    reply_to: process.Subject(List(#(BoardId, String))),
  )
}


pub type DirectMessage {
  DirectMessage(
    from: Username,
    to: Username,
    content: String,
    timestamp: Timestamp,
  )
}

pub type Subreddit {
  Subreddit(
    name: BoardId,
    description: String,
    subscribers: Set(Username),
    posts: List(Submission),
  )
}

pub type BoardId =
  String

pub type Submission {
  Post(
    id: PostId,
    title: String,
    content: String,
    author: Username,
    comments: Dict(CommentId, Reply),
    upvote: Int,
    downvote: Int,
    timestamp: Timestamp,
  )
}

pub type Reply {
  Comment(
    id: CommentId,
    content: String,
    parent_id: Option(CommentId),
    author: Username,
    timestamp: Timestamp,
    upvote: Int,
    downvote: Int,
  )
}

pub fn uuid_gen() -> Uuid {
  let assert <<a:size(48), _:size(4), b:size(12), _:size(2), c:size(62)>> =
    crypto.strong_random_bytes(16)

  let value = <<a:size(48), 4:size(4), b:size(12), 2:size(2), c:size(62)>>

  Uuid(value: value)
}

pub type Uuid {
  Uuid(value: BitArray)
}

pub type CommentId =
  Uuid

pub type PostId =
  Uuid

pub type VoteType {
  Upvote
  Downvote
}

pub type Username =
  String

