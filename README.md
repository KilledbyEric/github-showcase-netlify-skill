# GitHub 项目展示站发布 Skill

这是一个给 Codex/Agent 使用的中文 skill，用来帮助学生把 GitHub 项目数据整理成静态展示网站，并发布到 Netlify。

## 给学生的安装提示词

把下面这段话复制给你的 Agent：

```text
请使用 skill-installer 帮我安装这个 skill：
https://github.com/KilledbyEric/github-showcase-netlify-skill/tree/main/skills/github-showcase-netlify

安装完成后提醒我重启 Codex/Agent。
```

## 手动安装方式

如果你的 Agent 暂时不能自动安装，也可以手动安装：

```bash
mkdir -p ~/.codex/skills
git clone https://github.com/KilledbyEric/github-showcase-netlify-skill.git /tmp/github-showcase-netlify-skill
cp -R /tmp/github-showcase-netlify-skill/skills/github-showcase-netlify ~/.codex/skills/
```

安装后重启 Codex/Agent。

