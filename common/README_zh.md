
**补丁说明**

**1、通用补丁**

device/board/opc/common/patches

OpenHarmony4.1Release编译64位系统问题修复补丁：  
oh4.1_fix.diff

该补丁为repo diff生成，是24个仓库中的修改，没有办法统一打patch，网上搜到一个脚本可以自动打，但是效果上不太可靠，在下面贴出仅供参考。
```
## Script to patch up diff reated by `repo diff`

if [ -z "$1" ] || [ ! -e "$1" ]; then
    echo "Usages: $0 &lt;repo_diff_file&gt;";
    exit 0;
fi

rm -fr _tmp_splits*
cat $1 | csplit -qf '' -b "_tmp_splits.%d.diff" - '/^project.*\/$/' '{*}'

working_dir=`pwd`

for proj_diff in `ls _tmp_splits.*.diff`
do 
    chg_dir=`cat $proj_diff | grep '^project.*\/$' | cut -d " " -f 2`
    echo "FILE: $proj_diff $chg_dir"
    if [ -e $chg_dir ]; then
        ( cd $chg_dir; \
            cat $working_dir/$proj_diff | grep -v '^project.*\/$' | patch -Np1;);
    else
        echo "$0: Project directory $chg_dir don't exists.";
    fi
done
```