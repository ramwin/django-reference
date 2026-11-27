# django.utils 常用工具

`django.utils` 下面一堆小模块，日常写业务时最常用的几组。都是「知道有这东西就不用手写」
的类型，不要重新实现。

官方索引：<https://docs.djangoproject.com/en/stable/ref/utils/>

## crypto 随机串 / 签名

```python
from django.utils.crypto import get_random_string, salted_hmac, constant_time_compare

get_random_string(length=6)                      # 默认字符集: 大小写字母 + 数字
get_random_string(20, allowed_chars="0123456789")  # 自定义字符集,做验证码

# 带 salt 的签名,适合放进 cookie / URL 里防篡改
token = salted_hmac("reset-password", "user-42").hexdigest()

# 比较签名必须用常数时间比较,别用 ==
constant_time_compare(token, request.GET["token"])
```

`get_random_string` 用的是 `secrets`，**不要**用 `random.choice` 拼验证码。

## timezone 时区

```python
from django.utils import timezone

timezone.now()                    # 带时区的当前时间(USE_TZ=True 时是 aware)
timezone.localtime()              # 转成 settings.TIME_ZONE 时区
timezone.is_aware(dt)             # 判断有没有 tzinfo
timezone.make_aware(dt)           # naive -> aware
timezone.make_naive(dt)           # aware -> naive
```

- `USE_TZ = True` 时数据库里存 UTC，模板/日志里想按本地时间看就用 `localtime()`。
- `django.utils.timezone.utc` 在 Django 5.0 已删除，改用 `datetime.timezone.utc`。
- 细节见 [timezone时区](./timezone时区.md)。

## encoding 字符串

```python
from django.utils.encoding import force_str, smart_str, force_bytes

force_str(b"abc")        # bytes -> str,默认 utf-8
force_bytes("中文")       # str -> bytes
```

写兼容 bytes/str 的函数用它，不要手写 `isinstance` 判断。
`python_2_unicode_compatible` 是 py2 时代的东西，新代码不要用。

## text 文本处理

```python
from django.utils.text import slugify, Truncator, get_text_list

slugify("Hello World 你好")                 # 'hello-world'
slugify("你好 世界", allow_unicode=True)     # '你好-世界'
Truncator("很长的正文...").chars(20)         # 按字符截断,带省略号
Truncator("hello world foo").words(2)       # 按词截断
```

`slugify` 默认会**去掉**非 ASCII，中文标题要保留就 `allow_unicode=True`。

## timesince / dateparse 时间运算

```python
from django.utils.timesince import timesince, timeuntil
from django.utils.dateparse import parse_datetime, parse_date, parse_duration

timesince(created)                  # '3 days, 4 hours'
timeuntil(deadline)                 # '2 days'

parse_datetime("2024-03-01T10:00:00+08:00")   # ISO 8601 -> datetime
parse_date("2024-03-01")                      # -> date
parse_duration("P3DT10H")                     # ISO 8601 duration -> timedelta
```

`timesince` 的第二个参数是「相对哪个时间」，默认 `now()`；想做「截止还剩多久」用 `timeuntil`。

## html 安全输出

```python
from django.utils.html import format_html, strip_tags, escape

format_html("<a href='{}'>{}</a>", url, escape(name))   # 自动转义参数
strip_tags("<p>hello</p>")                              # 'hello'
```

- 拼接带用户输入的 HTML 用 `format_html`，**不要**用 `f"<a href='{url}'>"`；
- `format_html` 的参数会被转义，所以 URL/文本直接传，别提前 `escape` 两次。

## module_loading / functional

```python
from django.utils.module_loading import import_string
from django.utils.functional import cached_property, lazy

# 按字符串导入,settings 里常见的写法
cls = import_string("myapp.views.MyView")

class Report:
    @cached_property
    def rows(self):
        return list(self._query())      # 第一次访问才算,之后缓存
```

`cached_property` 的结果存在实例上，**实例级缓存**；`lazy` 返回代理对象，真正用到时才求值
（`gettext_lazy` 就是它）。

## 其他常被忘掉的

| 工具 | 用途 |
|---|---|
| `django.utils.safestring.mark_safe` | 标记字符串可安全渲染（慎用） |
| `django.utils.numberformat.format` | 千分位/小数位格式化 |
| `django.utils.http.urlencode` | 拼查询串 |
| `django.utils.feedgenerator` | 生成 RSS/Atom |
| `django.utils.autoreload` | 开发服务器自动重载的内部实现 |

## 版本记录

- v1（2026-11-27）：新建。使用模型：DeepSeek Harness `deepseek-flash`；
  本次会话 token 汇总见 AGENTS.md 的版本记录。
