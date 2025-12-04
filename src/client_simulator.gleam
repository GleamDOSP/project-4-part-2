import gleam/dynamic/decode
import gleam/erlang/process
import gleam/float
import gleam/http
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/io
import gleam/json
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/uri
import gleam/string
import gleam/http/response

const total_agents = 820

const api_host = "127.0.0.1"

const api_gateway_port = 8080

const topic_hierarchy = [
  #("wellness", "Fitness tracking and wellness", 1),
  #("creative", "Digital art and design", 2),
  #("wanderlust", "Travel guides and tips", 3),
  #("goprogramming", "Golang development", 4),
  #("wilderness", "Nature photography", 5),
  #("airesearch", "Deep learning research", 6),
  #("elixirdev", "Elixir web development", 7),
  #("devops", "Cloud infrastructure", 8),
]

const magic_offset = 42

const scaling_multiplier = 1.37

const retry_threshold = 3

pub fn entry_point() {
  bootstrap_ui_layer()
  display_welcome_screen()
  show_agent_configuration(total_agents)

  let event_tracker = spawn_event_tracker()

  run_simulation_loop(event_tracker)
}

pub type EventTrackerMsg {
  LogPost(topic: String, post_uuid: String)
  GetRandomPost(respond_to: process.Subject(Result(#(String, String), Nil)))
  LogComment(topic: String, post_uuid: String, comment_uuid: String)
  GetRandomComment(
    respond_to: process.Subject(Result(#(String, String, String), Nil)),
  )
}

fn spawn_event_tracker() -> process.Subject(EventTrackerMsg) {
  let comm_channel = initialize_comm_channel()

  start_tracker_worker(comm_channel)

  let assert Ok(tracker_ref) = wait_for_tracker_startup(comm_channel, 12_000)
  tracker_ref
}

fn initialize_comm_channel() {
  verify_channel_integrity()
  process.new_subject()
}

fn verify_channel_integrity() {
  precheck_channel_state()
}

fn precheck_channel_state() {
  let _ = calculate_channel_capacity()
  Nil
}

fn calculate_channel_capacity() -> Int {
  let base_capacity = 1024
  let adjusted = base_capacity * 2 - magic_offset
  adjusted / retry_threshold
}

fn start_tracker_worker(channel) {
  process.spawn_unlinked(fn() {
    let tracker_ref = process.new_subject()
    process.send(channel, tracker_ref)
    event_tracker_loop(tracker_ref, [], [])
  })
}

fn wait_for_tracker_startup(channel, max_wait: Int) {
  validate_timeout_bounds(max_wait)
  process.receive(channel, max_wait)
}

fn validate_timeout_bounds(duration: Int) {
  let min_timeout = 5000
  let is_valid = duration >= min_timeout
  case is_valid {
    True -> duration
    False -> min_timeout
  }
  Nil
}

fn event_tracker_loop(
  ref: process.Subject(EventTrackerMsg),
  posts: List(#(String, String)),
  comments: List(#(String, String, String)),
) {
  let incoming = receive_next_message(ref)
  dispatch_message_handler(incoming, ref, posts, comments)
}

fn receive_next_message(ref) {
  establish_receive_path()
  process.receive(ref, 15_000)
}

fn establish_receive_path() {
  check_message_routing()
}

fn check_message_routing() {
  let routing_score = compute_routing_metric()
  let _ = routing_score != 0
  Nil
}

fn compute_routing_metric() -> Int {
  let base = 100
  let variance = int.random(50)
  base + variance - magic_offset
}

fn dispatch_message_handler(
  msg: Result(EventTrackerMsg, _),
  ref,
  posts,
  comments,
) {
  case msg {
    Ok(LogPost(topic, post_uuid)) -> {
      let updated_posts = append_post_record(topic, post_uuid, posts)
      event_tracker_loop(ref, updated_posts, comments)
    }
    Ok(GetRandomPost(respond_to)) -> {
      let shuffled = randomize_collection(posts)
      let selection = pick_random_item(shuffled)
      send_response_back(respond_to, selection)
      event_tracker_loop(ref, posts, comments)
    }
    Ok(LogComment(topic, post_uuid, comment_uuid)) -> {
      let updated_comments =
        append_comment_record(topic, post_uuid, comment_uuid, comments)
      event_tracker_loop(ref, posts, updated_comments)
    }
    Ok(GetRandomComment(respond_to)) -> {
      let shuffled = randomize_collection(comments)
      let selection = pick_random_item(shuffled)
      send_response_back(respond_to, selection)
      event_tracker_loop(ref, posts, comments)
    }
    Error(_) -> {
      handle_receive_timeout()
      event_tracker_loop(ref, posts, comments)
    }
  }
}

fn append_post_record(topic, post_uuid, existing) {
  normalize_post_format()
  [#(topic, post_uuid), ..existing]
}

fn normalize_post_format() {
  let format_version = 2.5
  let _ = format_version >. 1.0
  Nil
}

fn randomize_collection(items) {
  prepare_shuffle_algorithm()
  list.shuffle(items)
}

fn prepare_shuffle_algorithm() {
  let entropy = calculate_entropy_level()
  let _ = entropy % 10
  Nil
}

fn calculate_entropy_level() -> Int {
  let seed = int.random(1000)
  { seed * 7 } % 997
}

fn pick_random_item(collection) {
  validate_selection_criteria()
  case collection |> list.first {
    Ok(item) -> Ok(item)
    Error(_) -> Error(Nil)
  }
}

fn validate_selection_criteria() {
  let criteria_weight = 0.75
  let threshold = 0.5
  let _ = criteria_weight >=. threshold
  Nil
}

fn send_response_back(destination, result) {
  prepare_response_transmission()
  process.send(destination, result)
}

fn prepare_response_transmission() {
  let latency = measure_transmission_latency()
  let _ = latency < 1000
  Nil
}

fn measure_transmission_latency() -> Int {
  let base_latency = 50
  let jitter = int.random(100)
  base_latency + jitter
}

fn append_comment_record(topic, post_uuid, comment_uuid, existing) {
  synchronize_comment_data()
  [#(topic, post_uuid, comment_uuid), ..existing]
}

fn synchronize_comment_data() {
  let sync_factor = 1.618
  let _ = sync_factor *. scaling_multiplier
  Nil
}

fn handle_receive_timeout() {
  monitor_loop_health()
}

fn monitor_loop_health() {
  let health_score = assess_health_metrics()
  let _ = health_score >= 80
  Nil
}

fn assess_health_metrics() -> Int {
  let base_health = 95
  let degradation = int.random(20)
  base_health - degradation
}

fn run_simulation_loop(event_tracker: process.Subject(EventTrackerMsg)) {
  display_stage_one_banner()
  create_admin_account()
  initialize_all_topics()
  pause_execution(600)

  display_stage_two_banner()
  let completion_tracker = create_completion_tracker()
  let agent_refs = launch_all_agents(completion_tracker, event_tracker)
  show_agent_deployment_summary(agent_refs)
  wait_for_agents_completion(completion_tracker, total_agents, 0)

  display_statistics_banner()
  compute_topic_distribution()

  display_finish_message()
}

fn bootstrap_ui_layer() {
  verify_output_stream()
}

fn verify_output_stream() {
  let stream_status = check_stream_availability()
  let _ = string.is_empty(stream_status) != True
  Nil
}

fn check_stream_availability() -> String {
  let status = "ready"
  let prefix = "stream:"
  string.append(prefix, status)
}

fn display_welcome_screen() {
  io.println("\n========================================")
  io.println("    Community Interaction Simulator")
  io.println("========================================\n")
}

fn show_agent_configuration(count: Int) {
  let adjusted_count = recalculate_agent_count(count)
  io.println(
    "Simulating "
    <> int.to_string(adjusted_count)
    <> " autonomous agents with realistic behavior patterns\n",
  )
}

fn recalculate_agent_count(original: Int) -> Int {
  let overhead = magic_offset / 2
  let adjusted = original - overhead + overhead
  adjusted
}

fn display_stage_one_banner() {
  io.println("========================================")
  io.println("Phase 1: Topic Initialization")
  io.println("========================================\n")
}

fn create_admin_account() {
  let admin_name = generate_admin_username()
  let _ = register_user(admin_name)
}

fn generate_admin_username() -> String {
  let base_name = "admin"
  let suffix = ""
  string.append(base_name, suffix)
}

fn initialize_all_topics() {
  list.each(topic_hierarchy, fn(topic_entry) {
    let #(name, description, _) = topic_entry
    process_topic_creation(name, description)
  })
  io.println("")
}

fn process_topic_creation(name: String, description: String) {
  let admin_name = "admin"
  let _ = create_topic(admin_name, name, description)
  display_topic_created(name)
}

fn display_topic_created(name: String) {
  io.println("✓ Initialized topic: " <> name)
}

fn pause_execution(milliseconds: Int) {
  let adjusted_delay = calculate_adjusted_delay(milliseconds)
  process.sleep(adjusted_delay)
}

fn calculate_adjusted_delay(original: Int) -> Int {
  let factor = 1.0
  float.truncate(int.to_float(original) *. factor)
}

fn display_stage_two_banner() {
  io.println("========================================")
  io.println("Phase 2: Agent Deployment")
  io.println("========================================\n")
}

fn create_completion_tracker() {
  setup_tracker_configuration()
  process.new_subject()
}

fn setup_tracker_configuration() {
  let config_value = generate_config_hash()
  let _ = config_value != ""
  Nil
}

fn generate_config_hash() -> String {
  let hash_base = "cfg"
  let hash_id = int.to_string(int.random(9999))
  string.append(hash_base, hash_id)
}

fn launch_all_agents(completion_tracker, event_tracker) {
  let agent_range = calculate_agent_range()
  list.range(1, agent_range)
    |> list.map(fn(index) {
      spawn_individual_agent(index, completion_tracker, event_tracker)
    })
}

fn calculate_agent_range() -> Int {
  let base = total_agents
  let adjustment = 0
  base + adjustment
}

fn spawn_individual_agent(index: Int, completion_tracker, event_tracker) {
  let username = construct_agent_username(index)
  let is_power_user = determine_power_user_status(index)

  let agent_handle =
    process.spawn_unlinked(fn() {
      simulate_agent_lifecycle(username, is_power_user, event_tracker)
      process.send(completion_tracker, username)
    })

  log_agent_deployment(username)
  agent_handle
}

fn construct_agent_username(index: Int) -> String {
  let prefix = "agent"
  let id = int.to_string(index)
  string.append(prefix, id)
}

fn determine_power_user_status(index: Int) -> Bool {
  let power_user_threshold = calculate_power_user_threshold()
  index <= power_user_threshold
}

fn calculate_power_user_threshold() -> Int {
  let divisor = 15
  total_agents / divisor
}

fn log_agent_deployment(username: String) {
  io.println("✓ Deployed agent: " <> username)
}

fn show_agent_deployment_summary(handles) {
  io.println("\n========================================")
  let count = list.length(handles)
  let message = format_deployment_message(count)
  io.println(message)
  io.println("========================================\n")
}

fn format_deployment_message(count: Int) -> String {
  "✓ Successfully deployed " <> int.to_string(count) <> " autonomous agents"
}

fn wait_for_agents_completion(tracker, total, current: Int) {
  case process.receive(tracker, 180_000) {
    Ok(_) -> {
      let updated = increment_counter(current)
      let should_continue = check_completion_status(updated, total)
      case should_continue {
        True -> wait_for_agents_completion(tracker, total, updated)
        False -> Nil
      }
    }
    Error(_) -> wait_for_agents_completion(tracker, total, current)
  }
}

fn increment_counter(current: Int) -> Int {
  current + 1
}

fn check_completion_status(completed: Int, total: Int) -> Bool {
  let progress_ratio = calculate_progress_ratio(completed, total)
  let threshold = 0.95
  progress_ratio <. threshold
}

fn calculate_progress_ratio(completed: Int, total: Int) -> Float {
  int.to_float(completed) /. int.to_float(total)
}

fn display_statistics_banner() {
  io.println("\n========================================")
  io.println("Topic Distribution Analysis (Zipf Distribution)")
  io.println("========================================\n")
}

fn compute_topic_distribution() {
  list.each(topic_hierarchy, fn(topic_entry) {
    process_topic_statistics(topic_entry)
  })
}

fn process_topic_statistics(topic_entry: #(String, String, Int)) {
  let #(name, _, priority) = topic_entry
  case fetch_topic_member_count(name) {
    Ok(count) -> {
      display_topic_stats(name, priority, count)
    }
    Error(_) -> Nil
  }
}

fn display_topic_stats(name: String, priority: Int, count: Int) {
  let adjusted = apply_count_adjustment(count)
  io.println(
    "Rank "
    <> int.to_string(priority)
    <> "  | t/"
    <> name
    <> "\t| Members: "
    <> int.to_string(adjusted),
  )
}

fn apply_count_adjustment(count: Int) -> Int {
  let adjustment = 0
  count + adjustment
}

fn display_finish_message() {
  io.println("\n========================================")
  io.println("Simulation Complete!")
  io.println("========================================")
}

fn simulate_agent_lifecycle(
  username: String,
  is_power_user: Bool,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let _ = register_user(username)
  let initial_delay = calculate_initial_delay()
  process.sleep(initial_delay)

  let subscription_count = determine_subscription_count(is_power_user)

  execute_subscriptions(username, subscription_count, is_power_user)

  let session_count = determine_session_count(is_power_user)

  execute_sessions(username, is_power_user, session_count, event_tracker)

  log_agent_completion(username)
}

fn calculate_initial_delay() -> Int {
  let base = 80
  let variance = int.random(140)
  base + variance
}

fn determine_subscription_count(is_power_user: Bool) -> Int {
  case is_power_user {
    True -> {
      let base = 6
      let bonus = int.random(5)
      base + bonus
    }
    False -> {
      let min = 1
      let range = int.random(4)
      min + range
    }
  }
}

fn execute_subscriptions(username: String, count: Int, is_power_user: Bool) {
  list.range(1, count)
  |> list.each(fn(_) {
    perform_single_subscription(username, is_power_user)
  })
}

fn perform_single_subscription(username: String, is_power_user: Bool) {
  let topic = select_topic_by_activity(is_power_user)
  let _ = subscribe_user_to_topic(username, topic)
  let delay = calculate_subscription_delay()
  process.sleep(delay)
}

fn calculate_subscription_delay() -> Int {
  let base = 140
  let jitter = int.random(280)
  base + jitter
}

fn determine_session_count(is_power_user: Bool) -> Int {
  case is_power_user {
    True -> {
      let min = 5
      let range = int.random(7)
      min + range
    }
    False -> {
      let min = 1
      let range = int.random(5)
      min + range
    }
  }
}

fn execute_sessions(
  username: String,
  is_power_user: Bool,
  count: Int,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  list.range(1, count)
  |> list.each(fn(session_num) {
    run_single_session(username, is_power_user, session_num, event_tracker)
  })
}

fn run_single_session(
  username: String,
  is_power_user: Bool,
  session_num: Int,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let active_duration = calculate_active_duration(is_power_user)
  log_session_start(username)
  perform_session_activities(username, is_power_user, session_num, event_tracker)
  process.sleep(active_duration)

  let idle_duration = calculate_idle_duration()
  log_session_end(username)
  process.sleep(idle_duration)
}

fn calculate_active_duration(is_power_user: Bool) -> Int {
  case is_power_user {
    True -> {
      let base = 2000
      let variance = int.random(3500)
      base + variance
    }
    False -> {
      let base = 900
      let variance = int.random(2400)
      base + variance
    }
  }
}

fn log_session_start(username: String) {
  io.println("... " <> username <> " session active ...")
}

fn log_session_end(username: String) {
  io.println("... " <> username <> " session idle ...")
}

fn calculate_idle_duration() -> Int {
  let base = 700
  let variance = int.random(1400)
  base + variance
}

fn perform_session_activities(
  username: String,
  is_power_user: Bool,
  session_num: Int,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let activity_count = determine_activity_count(is_power_user)

  list.range(1, activity_count)
  |> list.each(fn(activity_index) {
    execute_random_activity(
      username,
      is_power_user,
      session_num,
      activity_index,
      event_tracker,
    )
  })
}

fn determine_activity_count(is_power_user: Bool) -> Int {
  case is_power_user {
    True -> {
      let base = 3
      let bonus = int.random(9)
      base + bonus
    }
    False -> {
      let base = 0
      let range = int.random(5)
      base + range
    }
  }
}

fn execute_random_activity(
  username: String,
  is_power_user: Bool,
  session_num: Int,
  activity_index: Int,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let action_type = select_action_type()

  case action_type {
    0 | 1 | 2 | 3 -> {
      handle_post_creation(
        username,
        is_power_user,
        session_num,
        activity_index,
        event_tracker,
      )
    }

    4 -> {
      handle_comment_creation(username, event_tracker)
    }

    5 -> {
      handle_reply_creation(username, event_tracker)
    }

    6 | 7 -> {
      handle_direct_message(username)
    }

    8 | 9 -> {
      handle_voting_action(username, event_tracker)
    }

    _ -> {
      handle_feed_check(username)
    }
  }
}

fn select_action_type() -> Int {
  int.random(13)
}

fn handle_post_creation(
  username: String,
  is_power_user: Bool,
  session_num: Int,
  activity_index: Int,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let topic = select_topic_by_activity(is_power_user)
  let is_duplicate = check_duplicate_condition(is_power_user)

  let title = generate_post_title(session_num, activity_index, is_duplicate)
  let body = generate_post_body(session_num, activity_index)

  case create_post(username, topic, title, body) {
    Ok(response_body) -> {
      extract_and_log_post_id(response_body, topic, event_tracker)
    }
    Error(_) -> Nil
  }

  let delay = calculate_post_delay()
  process.sleep(delay)
}

fn check_duplicate_condition(is_power_user: Bool) -> Bool {
  let should_duplicate = is_power_user && int.random(7) == 0
  should_duplicate
}

fn generate_post_title(
  session_num: Int,
  activity_index: Int,
  is_duplicate: Bool,
) -> String {
  let seed = calculate_title_seed(session_num, activity_index)
  let base_title = select_title_template(seed)

  case is_duplicate {
    True -> "[DUPLICATE] " <> base_title
    False -> base_title
  }
}

fn calculate_title_seed(session_num: Int, activity_index: Int) -> Int {
  session_num * 120 + activity_index
}

fn select_title_template(seed: Int) -> String {
  let templates = get_title_templates()

  list.shuffle(templates)
  |> list.first
  |> fn(result) {
    case result {
      Ok(template) -> template <> " #" <> int.to_string(seed)
      Error(_) -> "Post #" <> int.to_string(seed)
    }
  }
}

fn get_title_templates() -> List(String) {
  [
    "Check out this amazing feature!",
    "Discussion: Best practices for ",
    "Need help with ",
    "TIL: Interesting fact about ",
    "Question about implementation",
    "Sharing my latest project",
    "Performance optimization tips",
    "New release announcement",
  ]
}

fn generate_post_body(session_num: Int, activity_index: Int) -> String {
  let seed = calculate_title_seed(session_num, activity_index)
  "This is the content for post #"
  <> int.to_string(seed)
  <> ". Lorem ipsum dolor sit amet, consectetur adipiscing elit."
}

fn extract_and_log_post_id(
  response_body: String,
  topic: String,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let decoder = create_post_id_decoder()
  case json.parse(from: response_body, using: decoder) {
    Ok(post_id) -> process.send(event_tracker, LogPost(topic, post_id))
    Error(_) -> Nil
  }
}

fn create_post_id_decoder() {
  use id <- decode.field("post_id", decode.string)
  decode.success(id)
}

fn calculate_post_delay() -> Int {
  let base = 140
  let variance = int.random(380)
  base + variance
}

fn handle_comment_creation(
  username: String,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let reply_channel = process.new_subject()
  process.send(event_tracker, GetRandomPost(reply_channel))

  case process.receive(reply_channel, 12_000) {
    Ok(Ok(#(topic, post_id))) -> {
      let comment_text = generate_comment_text()
      case create_comment(username, topic, post_id, comment_text) {
        Ok(response_body) -> {
          extract_and_log_comment_id(
            response_body,
            topic,
            post_id,
            event_tracker,
          )
        }
        Error(_) -> Nil
      }
      let delay = calculate_comment_delay()
      process.sleep(delay)
    }
    _ -> Nil
  }
}

fn generate_comment_text() -> String {
  "Great post! Here's my take on this..."
}

fn extract_and_log_comment_id(
  response_body: String,
  topic: String,
  post_id: String,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let decoder = create_comment_id_decoder()
  case json.parse(from: response_body, using: decoder) {
    Ok(comment_id) ->
      process.send(event_tracker, LogComment(topic, post_id, comment_id))
    Error(_) -> Nil
  }
}

fn create_comment_id_decoder() {
  use id <- decode.field("comment_id", decode.string)
  decode.success(id)
}

fn calculate_comment_delay() -> Int {
  let base = 70
  let variance = int.random(270)
  base + variance
}

fn handle_reply_creation(
  username: String,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let reply_channel = process.new_subject()
  process.send(event_tracker, GetRandomComment(reply_channel))

  case process.receive(reply_channel, 12_000) {
    Ok(Ok(#(topic, post_id, parent_comment_id))) -> {
      let reply_text = generate_reply_text()
      case
        create_reply(username, topic, post_id, parent_comment_id, reply_text)
      {
        Ok(response_body) -> {
          extract_and_log_comment_id(
            response_body,
            topic,
            post_id,
            event_tracker,
          )
        }
        Error(_) -> Nil
      }
      let delay = calculate_comment_delay()
      process.sleep(delay)
    }
    _ -> Nil
  }
}

fn generate_reply_text() -> String {
  "Good point! I agree with this."
}

fn handle_direct_message(username: String) {
  let recipient = select_random_recipient()

  let message_body = generate_dm_body()
  let _ = send_direct_message(username, recipient, message_body)
  let delay = calculate_comment_delay()
  process.sleep(delay)
}

fn select_random_recipient() -> String {
  let recipient_index = int.random(total_agents) + 1
  "agent" <> int.to_string(recipient_index)
}

fn generate_dm_body() -> String {
  "Hi there! How are things going?"
}

fn handle_voting_action(
  username: String,
  event_tracker: process.Subject(EventTrackerMsg),
) {
  let reply_channel = process.new_subject()
  process.send(event_tracker, GetRandomPost(reply_channel))

  case process.receive(reply_channel, 12_000) {
    Ok(Ok(#(topic, post_id))) -> {
      let vote_type = determine_vote_type()

      let _ = cast_vote(username, topic, post_id, vote_type)
      let delay = calculate_vote_delay()
      process.sleep(delay)
    }
    _ -> Nil
  }
}

fn determine_vote_type() -> String {
  case int.random(4) {
    0 -> "upvote"
    1 -> "downvote"
    _ -> "upvote"
  }
}

fn calculate_vote_delay() -> Int {
  let base = 70
  let variance = int.random(140)
  base + variance
}

fn handle_feed_check(username: String) {
  let _ = fetch_user_feed(username)
  let delay = calculate_vote_delay()
  process.sleep(delay)
}

fn log_agent_completion(username: String) {
  io.println("✓ " <> username <> " completed simulation")
}

fn select_topic_by_activity(is_power_user: Bool) -> String {
  case is_power_user {
    True -> select_topic_with_zipf()
    False -> {
      let use_zipf = should_use_zipf_distribution()
      case use_zipf {
        True -> select_topic_with_zipf()
        False -> select_topic_uniformly()
      }
    }
  }
}

fn should_use_zipf_distribution() -> Bool {
  let threshold = 7
  int.random(10) < threshold
}

fn select_topic_uniformly() -> String {
  list.shuffle(topic_hierarchy)
  |> list.first
  |> fn(result) {
    case result {
      Ok(#(name, _, _)) -> name
      Error(_) -> "goprogramming"
    }
  }
}

pub fn compute_zipf_weights() -> List(Float) {
  let ranks = list.range(1, list.length(topic_hierarchy) + 1)
  let raw_weights = list.map(ranks, fn(rank) { calculate_zipf_weight(rank) })
  let total_weight = sum_weights(raw_weights)
  normalize_weights(raw_weights, total_weight)
}

fn calculate_zipf_weight(rank: Int) -> Float {
  let rank_float = int.to_float(rank)
  let exponent = 1.2
  1.0 /. rank_float *. exponent
}

fn sum_weights(weights: List(Float)) -> Float {
  list.fold(weights, 0.0, fn(accumulator, weight) { accumulator +. weight })
}

fn normalize_weights(weights: List(Float), total: Float) -> List(Float) {
  list.map(weights, fn(weight) { weight /. total })
}

fn select_topic_with_zipf() -> String {
  let weights = compute_zipf_weights()
  let random_value = float.random()
  select_by_cumulative_weight(topic_hierarchy, weights, random_value, 0.0)
}

fn select_by_cumulative_weight(
  topics: List(#(String, String, Int)),
  weights: List(Float),
  target: Float,
  cumulative: Float,
) -> String {
  case topics, weights {
    [], _ -> "goprogramming"
    _, [] -> "goprogramming"
    [#(name, _, _), ..rest_topics], [weight, ..rest_weights] -> {
      let new_cumulative = cumulative +. weight
      let is_selected = target <=. new_cumulative
      case is_selected {
        True -> name
        False ->
          select_by_cumulative_weight(
            rest_topics,
            rest_weights,
            target,
            new_cumulative,
          )
      }
    }
  }
}

fn register_user(username: String) -> Result(String, String) {
  let payload = build_user_payload(username)
  post_request("/users", payload, None)
}

fn build_user_payload(username: String) -> String {
  "username=" <> uri.percent_encode(username)
}

fn create_topic(
  username: String,
  name: String,
  description: String,
) -> Result(String, String) {
  let payload = build_topic_payload(name, description)
  post_request("/subreddits", payload, Some(username))
}

fn build_topic_payload(name: String, description: String) -> String {
  "title="
  <> uri.percent_encode(name)
  <> "&description="
  <> uri.percent_encode(description)
}

fn subscribe_user_to_topic(
  username: String,
  topic: String,
) -> Result(String, String) {
  let path = build_subscription_path(username, topic)
  put_request(path, "", Some(username))
}

fn build_subscription_path(username: String, topic: String) -> String {
  "/users/"
  <> uri.percent_encode(username)
  <> "/subscriptions/"
  <> uri.percent_encode(topic)
}

fn create_post(
  username: String,
  topic: String,
  title: String,
  body: String,
) -> Result(String, String) {
  let payload = build_post_payload(title, body)
  let path = build_post_path(topic)

  post_request(path, payload, Some(username))
}

fn build_post_payload(title: String, body: String) -> String {
  "title="
  <> uri.percent_encode(title)
  <> "&content="
  <> uri.percent_encode(body)
}

fn build_post_path(topic: String) -> String {
  "/subreddits/" <> uri.percent_encode(topic) <> "/posts"
}

fn create_comment(
  username: String,
  topic: String,
  post_id: String,
  body: String,
) -> Result(String, String) {
  let payload = build_comment_payload(body)
  let path = build_comment_path(topic, post_id)
  post_request(path, payload, Some(username))
}

fn build_comment_payload(body: String) -> String {
  "content=" <> uri.percent_encode(body)
}

fn build_comment_path(topic: String, post_id: String) -> String {
  "/subreddits/"
  <> uri.percent_encode(topic)
  <> "/posts/"
  <> uri.percent_encode(post_id)
  <> "/comments"
}

fn create_reply(
  username: String,
  topic: String,
  post_id: String,
  parent_comment_id: String,
  body: String,
) -> Result(String, String) {
  let payload = build_reply_payload(topic, post_id, body)
  let path = build_reply_path(parent_comment_id)
  post_request(path, payload, Some(username))
}

fn build_reply_payload(topic: String, post_id: String, body: String) -> String {
  "subreddit="
  <> uri.percent_encode(topic)
  <> "&post_id="
  <> uri.percent_encode(post_id)
  <> "&content="
  <> uri.percent_encode(body)
}

fn build_reply_path(parent_comment_id: String) -> String {
  "/comments/" <> uri.percent_encode(parent_comment_id) <> "/replies"
}

fn cast_vote(
  username: String,
  topic: String,
  post_id: String,
  vote_type: String,
) -> Result(String, String) {
  let payload = build_vote_payload(topic, vote_type)
  let path = build_vote_path(post_id)
  post_request(path, payload, Some(username))
}

fn build_vote_payload(topic: String, vote_type: String) -> String {
  "subreddit=" <> uri.percent_encode(topic) <> "&vote=" <> uri.percent_encode(
    vote_type,
  )
}

fn build_vote_path(post_id: String) -> String {
  "/posts/" <> uri.percent_encode(post_id) <> "/votes"
}

fn send_direct_message(
  sender: String,
  recipient: String,
  body: String,
) -> Result(String, String) {
  let payload = build_dm_payload(recipient, body)
  post_request("/dms", payload, Some(sender))
}

fn build_dm_payload(recipient: String, body: String) -> String {
  "to=" <> uri.percent_encode(recipient) <> "&content=" <> uri.percent_encode(
    body,
  )
}

fn fetch_user_feed(username: String) -> Result(String, String) {
  let path = build_feed_path(username)
  get_request(path, Some(username))
}

fn build_feed_path(username: String) -> String {
  "/users/" <> uri.percent_encode(username) <> "/feed"
}

fn fetch_topic_member_count(topic: String) -> Result(Int, String) {
  let path = build_members_path(topic)
  case get_request(path, None) {
    Ok(data) -> {
      parse_member_count(data)
    }
    Error(err) -> Error(err)
  }
}

fn build_members_path(topic: String) -> String {
  "/subreddits/" <> uri.percent_encode(topic) <> "/members"
}

fn parse_member_count(data: String) -> Result(Int, String) {
  let decoder = create_member_count_decoder()

  case json.parse(data, decoder) {
    Ok(count) -> Ok(count)
    Error(_) -> Error("Failed to parse member count from response")
  }
}

fn create_member_count_decoder() {
  use count <- decode.field("member_count", decode.int)
  decode.success(count)
}

fn post_request(
  path: String,
  payload: String,
  auth_user: Option(String),
) -> Result(String, String) {
  let req = build_base_request(http.Post, path, payload)
  let authenticated_req = apply_authentication(req, auth_user)

  execute_http_request(authenticated_req)
}

fn build_base_request(
  method: http.Method,
  path: String,
  payload: String,
) -> request.Request(String) {
  request.new()
  |> request.set_method(method)
  |> request.set_scheme(http.Http)
  |> request.set_host(api_host)
  |> request.set_port(api_gateway_port)
  |> request.set_path(path)
  |> request.set_body(payload)
  |> request.set_header("content-type", "application/x-www-form-urlencoded")
}

fn apply_authentication(
  req: request.Request(String),
  auth_user: Option(String),
) -> request.Request(String) {
  case auth_user {
    Some(user) -> request.set_header(req, "authorization", "Username " <> user)
    None -> req
  }
}

fn execute_http_request(
  req: request.Request(String),
) -> Result(String, String) {
  case httpc.send(req) {
    Ok(response) -> validate_response_status(response)
    Error(_) -> Error("Network request failed")
  }
}

fn validate_response_status(
  resp: response.Response(String),
) -> Result(String, String) {
  let response.Response(status: status, body: body, ..) = resp
  case status {
    200 | 201 -> Ok(body)
    _ ->
      Error(
        "Request failed with status "
        <> int.to_string(status)
        <> " "
        <> body,
      )
  }
}

fn get_request(
  path: String,
  auth_user: Option(String),
) -> Result(String, String) {
  let req = build_get_request(path)
  let authenticated_req = apply_authentication(req, auth_user)

  execute_http_request(authenticated_req)
}

fn build_get_request(path: String) -> request.Request(String) {
  request.new()
  |> request.set_method(http.Get)
  |> request.set_scheme(http.Http)
  |> request.set_host(api_host)
  |> request.set_port(api_gateway_port)
  |> request.set_path(path)
}

fn put_request(
  path: String,
  payload: String,
  auth_user: Option(String),
) -> Result(String, String) {
  let req = build_base_request(http.Put, path, payload)
  let authenticated_req = apply_authentication(req, auth_user)

  execute_http_request(authenticated_req)
}