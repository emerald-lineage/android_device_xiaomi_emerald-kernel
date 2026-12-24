/* SPDX-License-Identifier: GPL-2.0 */
/* Minimal reconstruction of Xiaomi closed include/mi_module.h (drivers/mihw).
 * Layout of metis_choose_cpu_args: 48 bytes (0x0 min_task_util, 0x8 skip_cpumask,
 * 0x10 start_clus_cpumask, 0x18 render_clus_cpumask, 0x20 cpu_halt_cpumask,
 * 0x28 order_index, 0x2c end_index). MI_SCHED_TYPE=2 (arrays 16 bytes, stride 8). */
#ifndef _MI_MODULE_H_
#define _MI_MODULE_H_
#include <linux/types.h>
#include <linux/sched.h>
#include <linux/cpumask.h>

#ifndef MI_SCHED_TYPE
#define MI_SCHED_TYPE 2
#endif

struct enqueue_task_fair_hooks {
	void (*f)(struct rq *rq, struct task_struct *p, int flags);
};

struct dequeue_task_fair_hooks {
	void (*f)(struct rq *rq, struct task_struct *p, int flags);
};

struct mi_try_to_wake_up_hooks {
	void (*f)(void *unused, struct task_struct *p);
};

struct walt_get_indicies_hooks {
	void (*f)(struct task_struct *p, int *order_index, int *end_index,
		  int num_sched_clusters, bool *check_return);
};

struct find_energy_cpu_hooks {
	void (*f)(struct task_struct *p, int cpu, struct cpumask *cpus);
};

struct metis_choose_cpu_args {
	unsigned long min_task_util;
	struct cpumask *skip_cpumask;
	struct cpumask *start_clus_cpumask;
	struct cpumask *render_clus_cpumask;
	struct cpumask *cpu_halt_cpumask;
	int order_index;
	int end_index;
};
#endif
