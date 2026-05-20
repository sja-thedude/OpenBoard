module ApplicationHelper
  def sidebar_link(label, path, active: false, &block)
    classes = "flex items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium transition"
    classes += active ? " bg-slate-800 text-white" : " text-slate-300 hover:bg-slate-800 hover:text-white"
    link_to path, class: classes do
      safe_join([ capture(&block), content_tag(:span, label) ])
    end
  end

  def user_avatar(user, size: 8, text: "text-xs")
    return "" if user.blank?

    dimension = "h-#{size} w-#{size}"
    if user.avatar.attached?
      image_tag user.avatar.variant(resize_to_fill: [ 64, 64 ]), class: "#{dimension} rounded-full object-cover", alt: user.display_name
    else
      content_tag :span, user.initials,
                  class: "flex #{dimension} items-center justify-center rounded-full #{user.avatar_color} #{text} font-semibold text-white",
                  title: user.display_name
    end
  end

  def label_chip(label, removable: false, remove_path: nil)
    content_tag :span, class: "inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-medium",
                       style: "background-color: #{label.color}; color: #{label.text_color};" do
      chip = label.name.dup
      if removable && remove_path
        chip = safe_join([
          label.name,
          link_to("×", remove_path, data: { turbo_method: :delete }, class: "ml-0.5 font-bold opacity-80 hover:opacity-100")
        ])
      end
      chip
    end
  end

  def priority_badge(task)
    content_tag :span, task.priority.humanize,
                class: "inline-flex items-center rounded-full px-2 py-0.5 text-xs font-medium #{task.priority_color}"
  end

  def status_badge(task)
    content_tag :span, task.status.humanize,
                class: "inline-flex items-center rounded-full px-2 py-0.5 text-xs font-medium #{task.status_color}"
  end

  def due_date_label(task)
    return if task.due_date.blank?

    classes = task.overdue? ? "text-rose-600 font-medium" : "text-slate-500"
    content_tag :span, class: "inline-flex items-center gap-1 text-xs #{classes}" do
      safe_join([
        tag.svg(class: "h-3.5 w-3.5", fill: "none", viewBox: "0 0 24 24", "stroke-width": "1.5", stroke: "currentColor") do
          tag.path("stroke-linecap": "round", "stroke-linejoin": "round", d: "M6.75 3v2.25M17.25 3v2.25M3 18.75V7.5a2.25 2.25 0 0 1 2.25-2.25h13.5A2.25 2.25 0 0 1 21 7.5v11.25m-18 0A2.25 2.25 0 0 0 5.25 21h13.5A2.25 2.25 0 0 0 21 18.75m-18 0v-7.5A2.25 2.25 0 0 1 5.25 9h13.5A2.25 2.25 0 0 1 21 11.25v7.5")
        end,
        task.due_date.strftime("%b %-d")
      ])
    end
  end
end
