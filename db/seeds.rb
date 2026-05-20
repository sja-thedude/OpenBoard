# OpenBoard sample data
#
# Creates the "Acme Inc" organization with a team, labels, three projects,
# kanban boards populated with tasks, comments, time entries and activity.
#
# Run with: bin/rails db:seed

puts "🌱 Seeding OpenBoard…"

# Idempotent reset (safe to re-run in development).
[ Activity, Notification, TimeEntry, Attachment, TaskLabel, Comment, Task, Column, Board, Label, Project, User, Organization ].each(&:destroy_all)

org = Organization.create!(name: "Acme Inc", plan: :pro)

admin    = org.users.create!(name: "Ava Sterling",   email: "admin@acme.test",    password: "password", role: :admin)
manager  = org.users.create!(name: "Marcus Lee",     email: "manager@acme.test",  password: "password", role: :manager)
member   = org.users.create!(name: "Mia Chen",       email: "member@acme.test",   password: "password", role: :member)
designer = org.users.create!(name: "Diego Alvarez",  email: "designer@acme.test", password: "password", role: :member)
dev      = org.users.create!(name: "Priya Nair",     email: "dev@acme.test",      password: "password", role: :member)

label_records = {
  "Bug"     => "#ef4444",
  "Feature" => "#6366f1",
  "Design"  => "#ec4899",
  "Urgent"  => "#f59e0b",
  "Backend" => "#10b981",
  "Docs"    => "#0ea5e9"
}.each_with_object({}) { |(name, color), h| h[name] = org.labels.create!(name: name, color: color) }

status_for_column = { "To Do" => :todo, "In Progress" => :in_progress, "In Review" => :in_review, "Done" => :done }

projects = {
  "Website Redesign" => {
    description: "Rebuild the marketing site with a fresh brand and a faster stack.",
    tasks: [
      [ "To Do",       "Audit current site performance",      :high,   member,   [ "Bug" ],              3 ],
      [ "To Do",       "Collect competitor design references", :low,    designer, [ "Design" ],           5 ],
      [ "To Do",       "Write new homepage copy",             :medium, manager,  [ "Docs" ],             7 ],
      [ "In Progress", "Design new homepage hero",            :high,   designer, [ "Design", "Feature" ], 2 ],
      [ "In Progress", "Set up Tailwind design tokens",       :medium, dev,      [ "Backend" ],          4 ],
      [ "In Review",   "Implement responsive navigation",     :medium, dev,      [ "Feature" ],          1 ],
      [ "Done",        "Choose hosting provider",             :low,    admin,    [],                  -2 ],
      [ "Done",        "Finalize brand color palette",        :medium, designer, [ "Design" ],          -4 ]
    ]
  },
  "Mobile App Launch" => {
    description: "Ship the iOS and Android apps backed by the OpenBoard API.",
    tasks: [
      [ "To Do",       "Define API authentication flow",      :urgent, dev,      [ "Backend", "Urgent" ], 1 ],
      [ "To Do",       "Design onboarding screens",           :medium, designer, [ "Design" ],            6 ],
      [ "In Progress", "Build task list screen",              :high,   dev,      [ "Feature" ],           3 ],
      [ "In Progress", "Integrate push notifications",        :high,   member,   [ "Feature" ],           4 ],
      [ "In Review",   "QA: login & sign-up",                 :medium, manager,  [ "Bug" ],               2 ],
      [ "Done",        "Set up CI pipeline",                  :low,    dev,      [ "Backend" ],          -3 ]
    ]
  },
  "Q3 Marketing Campaign" => {
    description: "Plan and execute the product launch campaign for Q3.",
    tasks: [
      [ "To Do",       "Draft launch blog post",              :medium, manager,  [ "Docs" ],              8 ],
      [ "To Do",       "Plan social media calendar",          :low,    member,   [],                   10 ],
      [ "In Progress", "Design launch email template",        :medium, designer, [ "Design" ],            3 ],
      [ "In Review",   "Review ad budget proposal",           :high,   admin,    [ "Urgent" ],            1 ],
      [ "Done",        "Define campaign KPIs",                :medium, manager,  [],                   -5 ]
    ]
  }
}

projects.each do |name, data|
  project = org.projects.create!(name: name, description: data[:description])
  board = project.boards.first
  columns = board.columns.index_by(&:name)
  Activity.create!(action: "created", description: "created project #{name}", user: admin, project: project)

  data[:tasks].each_with_index do |(col_name, title, priority, assignee, label_names, due_offset), index|
    task = columns[col_name].tasks.create!(
      title: title,
      description: "#{title}. Part of the #{name} project.",
      priority: priority,
      status: status_for_column[col_name],
      assignee: assignee,
      due_date: Date.current + due_offset,
      position: index
    )
    label_names.each { |label_name| task.labels << label_records[label_name] }
    Activity.create!(action: "created", description: "created task #{title}", user: assignee, project: project, task: task)
  end
end

# Comments + time tracking on a representative task.
sample_task = org.tasks.find_by(title: "Design new homepage hero")
if sample_task
  sample_task.comments.create!(user: manager,  body: "Let's keep the hero bold and minimal — one strong headline.")
  sample_task.comments.create!(user: designer, body: "Agreed. I'll mock up two directions by tomorrow.")
  sample_task.time_entries.create!(user: designer, hours: 3.5, description: "Initial hero exploration", date: Date.current - 1)
  sample_task.time_entries.create!(user: designer, hours: 2,   description: "Refined layout",            date: Date.current)
  Activity.create!(action: "commented", description: "commented on #{sample_task.title}", user: manager, project: sample_task.project, task: sample_task)
end

# Notifications for the demo member account.
org.tasks.where(assignee: member).limit(3).each do |task|
  member.notifications.create!(message: "You were assigned to “#{task.title}”", link: "/tasks/#{task.id}")
end
member.notifications.create!(message: "Marcus Lee mentioned you in a comment", link: "/dashboard", read: true)

puts "✅ Done!"
puts "   #{org.name}: #{org.projects.count} projects, #{org.tasks.count} tasks, #{org.users.count} members"
puts "   Sign in: admin@acme.test / password  (also manager@, member@, designer@, dev@)"
