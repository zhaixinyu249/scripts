#!/bin/bash

# 查看配置文件
Cat_conf() {
    case $1 in
        "pop")
            local _file="/data/kuaicdn/bbiz/pop/args.conf"
            ;;
        "ant")
            local _file="/data/kuaicdn/bbiz/ant/config.conf"
            ;;
    esac
    echo "当前配置文件为："
    cat $_file
}

# 删除非pop缓存
Delele_nopop_cache() {
    # 过滤掉的缓存目录名称
    SC_huanc="cache-bcdn\|instanc"
    Wen_jian=$(lsblk | grep "/disk/" | awk '{print $NF}')
    Wen_A() {
        local w_jian="$1"
        local _ljhc
        _ljhc=$(ls "$w_jian" | grep -v "$SC_huanc")
        if [[ -n "$_ljhc" ]]; then
            for _lj in $_ljhc; do
                echo "删除: ${w_jian:?}/${_lj:?}"
                [[ -n $_lj && -n $_ljhc ]] && rm -rf "${w_j:?}/${_lj:?}" &
            done
        fi
        wait
    }
    for w_j in $Wen_jian; do
        Wen_A "$w_j" &
    done
    wait
}

# pop修改配置文件
Pop_config() {
    _path_conf="/data/kuaicdn/bbiz/pop/args.conf"
    mkdir -p "$(dirname "$_path_conf")"

    # 参数带默认值：有传入且非空则用传入值，否则用默认值
    # 无需修改的字段对应参数位使用""（空字符串）占位
    local _bind_port="${1:-18501}"
    local _product="${2:-18}"
    local _upnp_control="${3:-5}"
    local _n_max_bw="${4:-10000}"

    cat >"$_path_conf" <<EOF
-product=$_product
-supplier=bendian
-netnames=m-ss-
-n-max-bw=$_n_max_bw
-write-flow=2
-upnp-control=$_upnp_control
-congestion-control=bbr
-bind-port=$_bind_port
EOF

    # 查看配置文件
    Cat_conf "pop"
}

# POP删除ID
Delete_popid() {
    #POP ID 路径
    rm -f /data/kuaicdn/bbiz/pop/meta/meta/peer_i
}

# ant创建配置文件
Ant_config() {
    _file="/data/kuaicdn/bbiz/ant/config.conf"
    mkdir -p ${_file%/*}
    cat >$_file <<EOF
max_bandwidth=10000 		
node_type=2
netdev=m-ss-
ips=$(ip r | grep "m-ss-" | grep -v "default" | awk '{print $NF}')
EOF

    # 查看配置文件
    Cat_conf "ant"
}

main() {
    case $1 in
        # 查看配置文件
        "catconf")
            Cat_conf "${@:2}"
            ;;
        # 更换ip
        "update_ip")
            bash <(curl -sSfLk https://gitee.com/zhaixinyu249/scripts/raw/main/BDKJ/baidu_update_ip.sh) "${@:2}"
            ;;
        # 删除非pop缓存
        "delele_nopop_cache")
            Delele_nopop_cache
            ;;
        # pop修改配置文件
        "update_pop_config")
            Pop_config "${@:2}"
            ;;
        # pop删除id
        "delete_popid")
            Delete_popid
            ;;
        # ant创建配置文件
        "update_ant_config")
            Ant_config
            ;;
    esac
}

main "$@"